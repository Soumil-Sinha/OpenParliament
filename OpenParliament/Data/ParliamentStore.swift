//
//  ParliamentStore.swift
//  OpenParliament
//
//  The app's single source of truth. Loads the dataset from the server's
//  PostgreSQL database, keeps the device's followed bills in sync, and holds
//  the lookups that join members, bills, schemes, speeches and committees.
//
//  When the server can't be reached the user may continue with the bundled
//  `SampleData`. Follows made in that mode are kept on the device and sent to
//  the server the next time it answers.
//

import Foundation
import Observation

@Observable
final class ParliamentStore {

    enum Phase: Equatable {
        case idle
        case loading
        case ready
        case failed(String)
    }

    enum Source: Equatable {
        /// Records came from the server and follows sync to the database.
        case server
        /// Records are the bundled sample data; follows stay on the device.
        case bundled
    }

    // MARK: - State

    private(set) var mps: [MP] = []
    private(set) var bills: [Bill] = []
    private(set) var schemes: [BudgetScheme] = []
    private(set) var speeches: [Speech] = []
    /// Every committee at least one member sits on, sorted by name.
    private(set) var committees: [Committee] = []
    /// Followed bill IDs, most recently followed first.
    private(set) var followedBillIDs: [String] = []
    /// Followers per bill across all devices. Only known when online.
    private(set) var followerCounts: [String: Int] = [:]
    /// Followed bills that changed stage since they were last seen.
    private(set) var stageUpdates: [StageUpdate] = []

    private(set) var phase: Phase = .idle
    private(set) var source: Source = .server
    private(set) var lastSynced: Date?
    /// A non-fatal problem worth telling the user about — a failed refresh or
    /// a follow that couldn't be saved. Cleared by `dismissNotice()`.
    private(set) var notice: String?

    /// Called with stage changes the moment they are detected, so the app can
    /// raise an alert. Not part of the observed state.
    @ObservationIgnored var onStageUpdates: (([StageUpdate]) -> Void)?

    @ObservationIgnored private var api: ParliamentAPI
    private let ledger: FollowLedger

    init(
        api: ParliamentAPI = ParliamentAPI(baseURL: APIConfiguration.baseURL),
        defaults: UserDefaults = .standard
    ) {
        self.api = api
        self.ledger = FollowLedger(defaults: defaults)
        self.stageUpdates = ledger.unreadUpdates
    }

    var hasContent: Bool { !mps.isEmpty || !bills.isEmpty || !schemes.isEmpty }
    var serverURL: URL { api.baseURL }
    /// Follows and unfollows made offline that the server hasn't received.
    var pendingFollowCount: Int { ledger.pending.count }

    // MARK: - Loading

    /// Fetches everything from the server. On first launch a failure moves to
    /// `.failed`; on a refresh the existing records are kept and a notice is
    /// raised instead.
    func load() async {
        guard phase != .loading else { return }
        let hadContent = hasContent
        phase = .loading

        do {
            async let snapshot = api.snapshot()
            async let follows = api.followedBillIDs()
            let (payload, followed) = try await (snapshot, follows)

            let loadedMPs = try payload.mps.map { try $0.toModel() }
            let loadedBills = try payload.bills.map { try $0.toModel() }
            let loadedSchemes = payload.schemes.map { $0.toModel() }
            let loadedSpeeches = try payload.speeches.map { try $0.toModel() }

            // Changes made offline win over what the server last stored.
            let pending = ledger.pending
            await replay(pending)
            let merged = FollowLedger.apply(pending, to: followed)

            apply(mps: loadedMPs, bills: loadedBills, schemes: loadedSchemes, speeches: loadedSpeeches)
            setFollowed(merged)
            followerCounts = (try? await api.followerCounts()) ?? [:]
            source = .server
            lastSynced = .now
            notice = nil
            phase = .ready
            detectStageChanges()
        } catch {
            if hadContent {
                notice = error.localizedDescription
                phase = .ready
            } else {
                phase = .failed(error.localizedDescription)
            }
        }
    }

    /// Continues without the server, on the records bundled with the app.
    func useBundledData() {
        apply(mps: SampleData.mps, bills: SampleData.bills, schemes: SampleData.schemes, speeches: SampleData.speeches)
        setFollowed(ledger.followedIDs)
        followerCounts = [:]
        source = .bundled
        phase = .ready
        detectStageChanges()
    }

    /// Points the store at a different server and reloads from it.
    func connect(to url: URL) async {
        APIConfiguration.save(url == APIConfiguration.defaultBaseURL ? nil : url)
        api = ParliamentAPI(baseURL: url)
        phase = .idle
        await load()
    }

    func checkConnection(to url: URL) async throws -> HealthDTO {
        try await ParliamentAPI(baseURL: url).health()
    }

    func dismissNotice() {
        notice = nil
    }

    private func apply(mps: [MP], bills: [Bill], schemes: [BudgetScheme], speeches: [Speech]) {
        self.mps = mps
        self.bills = bills
        self.schemes = schemes
        self.speeches = speeches
        self.committees = Set(mps.flatMap(\.committees))
            .map(Committee.init(name:))
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    // MARK: - Following

    func isFollowing(_ bill: Bill) -> Bool {
        followedBillIDs.contains(bill.id)
    }

    var followedBills: [Bill] {
        followedBillIDs.compactMap { bill(id: $0) }
    }

    /// Updates the UI immediately, then writes through to the server. If the
    /// write fails the change is rolled back and a notice explains why.
    /// Offline, the change is queued and sent on the next successful load.
    func setFollowing(_ follow: Bool, bill: Bill) async {
        guard follow != isFollowing(bill) else { return }
        let previous = followedBillIDs
        setFollowed(FollowLedger.apply([PendingFollow(billID: bill.id, follow: follow)], to: followedBillIDs))
        recordStage(of: bill, following: follow)

        guard source == .server else {
            ledger.enqueue(PendingFollow(billID: bill.id, follow: follow))
            return
        }
        do {
            if follow {
                try await api.follow(billID: bill.id)
            } else {
                try await api.unfollow(billID: bill.id)
            }
            ledger.clearPending(billID: bill.id)
            followerCounts[bill.id, default: 0] += follow ? 1 : -1
            followerCounts[bill.id] = max(followerCounts[bill.id] ?? 0, 0)
        } catch {
            setFollowed(previous)
            notice = "Couldn’t save that change. \(error.localizedDescription)"
        }
    }

    /// Followers across all devices, when the server has reported them.
    func followerCount(for bill: Bill) -> Int? {
        source == .server ? followerCounts[bill.id] ?? 0 : nil
    }

    private func setFollowed(_ ids: [String]) {
        let known = Set(bills.map(\.id))
        var seen = Set<String>()
        followedBillIDs = ids.filter { known.isEmpty || known.contains($0) }.filter { seen.insert($0).inserted }
        ledger.followedIDs = followedBillIDs
    }

    /// Sends queued offline changes. Each one that the server accepts is
    /// removed from the queue; the rest are kept for the next attempt.
    private func replay(_ changes: [PendingFollow]) async {
        for change in changes {
            do {
                if change.follow {
                    try await api.follow(billID: change.billID)
                } else {
                    try await api.unfollow(billID: change.billID)
                }
                ledger.clearPending(billID: change.billID)
            } catch {
                continue
            }
        }
    }

    // MARK: - Stage changes

    /// Reports followed bills whose stage moved since they were last seen,
    /// then remembers the current stages.
    private func detectStageChanges() {
        let result = FollowLedger.changes(
            lastSeen: ledger.lastSeenStages,
            followed: followedBillIDs,
            bills: bills
        )
        ledger.lastSeenStages = result.ledger
        guard !result.updates.isEmpty else { return }
        let fresh = result.updates.filter { update in !stageUpdates.contains { $0.id == update.id } }
        stageUpdates = fresh + stageUpdates.filter { old in !fresh.contains { $0.billID == old.billID } }
        ledger.unreadUpdates = stageUpdates
        onStageUpdates?(fresh)
    }

    private func recordStage(of bill: Bill, following: Bool) {
        var stages = ledger.lastSeenStages
        stages[bill.id] = following ? bill.stage.rawValue : nil
        ledger.lastSeenStages = stages
        if !following {
            stageUpdates.removeAll { $0.billID == bill.id }
            ledger.unreadUpdates = stageUpdates
        }
    }

    func update(for bill: Bill) -> StageUpdate? {
        stageUpdates.first { $0.billID == bill.id }
    }

    /// Marks every stage change as read.
    func acknowledgeStageUpdates() {
        stageUpdates = []
        ledger.unreadUpdates = []
    }

    /// For demonstrations: pretends the most recently followed bill that has
    /// moved past introduction was last seen one stage earlier, and runs the
    /// check again — producing the same update and alert a real change would.
    /// Returns false when no followed bill can be rewound.
    @discardableResult
    func simulateStageChange() -> Bool {
        guard let bill = followedBills.first(where: { $0.stage != .introduced }) else { return false }
        var stages = ledger.lastSeenStages
        stages[bill.id] = bill.stage.rawValue - 1
        ledger.lastSeenStages = stages
        detectStageChanges()
        return true
    }

    // MARK: - Lookups

    func mp(id: String) -> MP? {
        mps.first { $0.id == id }
    }

    func bill(id: String) -> Bill? {
        bills.first { $0.id == id }
    }

    func scheme(id: String) -> BudgetScheme? {
        schemes.first { $0.id == id }
    }

    func speech(id: String) -> Speech? {
        speeches.first { $0.id == id }
    }

    func committee(named name: String) -> Committee? {
        committees.first { $0.name == name }
    }

    /// Interventions on a bill, most recent first.
    func interventions(onBill billID: String) -> [Speech] {
        speeches.filter { $0.billID == billID }.sorted { $0.date > $1.date }
    }

    /// Everything a member said on the floor, most recent first.
    func interventions(byMP mpID: String) -> [Speech] {
        speeches.filter { $0.mpID == mpID }.sorted { $0.date > $1.date }
    }

    /// Distinct members who spoke on a bill, most recent intervention first.
    func speakers(onBill billID: String) -> [MP] {
        var seen = Set<String>()
        return interventions(onBill: billID).compactMap { speech in
            guard seen.insert(speech.mpID).inserted else { return nil }
            return mp(id: speech.mpID)
        }
    }

    /// Members on the record for a bill other than as debaters — sponsor,
    /// co-sponsors and committee members — in that order.
    func sponsorsAndCommittee(forBill billID: String) -> [BillParticipant] {
        let roles: [EngagementRole] = [.sponsor, .coSponsor, .committeeMember]
        return roles.flatMap { role in
            mps
                .filter { $0.engagements.contains(BillEngagement(billID: billID, role: role)) }
                .sorted { $0.name < $1.name }
                .map { BillParticipant(mp: $0, role: role) }
        }
    }

    func sponsor(ofBill billID: String) -> MP? {
        mps.first { $0.engagements.contains(BillEngagement(billID: billID, role: .sponsor)) }
    }

    /// Schemes through which a bill's provisions are funded.
    func linkedSchemes(for bill: Bill) -> [BudgetScheme] {
        bill.linkedSchemeIDs.compactMap { scheme(id: $0) }
    }

    /// Bills whose provisions are funded through a given scheme.
    func linkedBills(forScheme schemeID: String) -> [Bill] {
        bills.filter { $0.linkedSchemeIDs.contains(schemeID) }
    }

    // MARK: - Committees

    /// The committee a bill was referred to, read from its referral record.
    /// The longest matching name wins, so "Committee on Estimates" can never
    /// shadow a standing committee whose name contains it.
    func committee(for bill: Bill) -> Committee? {
        guard let referral = bill.committeeReferral else { return nil }
        return committees
            .filter { referral.detail.contains($0.name) }
            .max { $0.name.count < $1.name.count }
    }

    func members(of committee: Committee) -> [MP] {
        mps.filter { $0.committees.contains(committee.name) }
            .sorted { $0.name < $1.name }
    }

    /// Bills referred to a committee, most recent referral first.
    func billsReferred(to committee: Committee) -> [Bill] {
        bills
            .filter { self.committee(for: $0) == committee }
            .sorted { ($0.committeeReferral?.date ?? .distantPast) > ($1.committeeReferral?.date ?? .distantPast) }
    }

    // MARK: - Parties

    /// Parties with at least one member in the dataset, largest first.
    var parties: [Party] {
        Party.allCases
            .filter { party in mps.contains { $0.party == party } }
            .sorted { members(of: $0).count > members(of: $1).count }
    }

    func members(of party: Party) -> [MP] {
        mps.filter { $0.party == party }.sorted { $0.name < $1.name }
    }

    func averageAttendance(of party: Party) -> Double {
        let members = members(of: party)
        guard !members.isEmpty else { return 0 }
        return members.reduce(0) { $0 + $1.attendance } / Double(members.count)
    }

    /// Bills sponsored or co-sponsored by the party's members.
    func billsAuthored(by party: Party) -> [Bill] {
        let ids = Set(members(of: party).flatMap(\.authoredBillIDs))
        return bills.filter { ids.contains($0.id) }.sorted { $0.lastActivity > $1.lastActivity }
    }

    // MARK: - Activity

    /// Every dated step across all bills, most recent first.
    var stageActivity: [BillActivity] {
        bills
            .flatMap { bill in bill.stageHistory.map { BillActivity(bill: bill, event: $0) } }
            .sorted { $0.event.date > $1.event.date }
    }

    /// Steps and speeches on the bills this device follows, most recent first.
    var followedActivity: [ActivityItem] {
        let followed = Set(followedBillIDs)
        let steps = stageActivity
            .filter { followed.contains($0.bill.id) }
            .map { ActivityItem.stage($0) }
        let talk = speeches
            .filter { speech in speech.billID.map { followed.contains($0) } ?? false }
            .map { ActivityItem.speech($0) }
        return (steps + talk).sorted { $0.date > $1.date }
    }

    // MARK: - Search

    /// Matches every word of the query against members, bills, schemes,
    /// speeches and committees.
    func search(_ query: String) -> SearchResults {
        let words = query
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)
        guard !words.isEmpty else { return SearchResults() }

        func all(_ matches: (String) -> Bool) -> Bool { words.allSatisfy(matches) }

        return SearchResults(
            mps: mps.filter { mp in all(mp.matches) }.sorted { $0.name < $1.name },
            bills: bills.filter { bill in all(bill.matches) }.sorted { $0.lastActivity > $1.lastActivity },
            schemes: schemes.filter { scheme in all(scheme.matches) }.sorted { $0.name < $1.name },
            speeches: speeches.filter { speech in
                all { word in speech.matches(word) || (mp(id: speech.mpID)?.name.localizedCaseInsensitiveContains(word) ?? false) }
            }.sorted { $0.date > $1.date },
            committees: committees.filter { committee in all { committee.name.localizedCaseInsensitiveContains($0) } }
        )
    }

    // MARK: - Aggregates

    var averageAttendance: Double {
        guard !mps.isEmpty else { return 0 }
        return mps.reduce(0) { $0 + $1.attendance } / Double(mps.count)
    }

    var totalAllocation: Double {
        schemes.reduce(0) { $0 + $1.totalAllocation }
    }

    var totalActual: Double {
        schemes.reduce(0) { $0 + $1.totalActual }
    }

    var overallUtilisation: Double {
        totalAllocation > 0 ? totalActual / totalAllocation * 100 : 0
    }

    /// "2021–22 to 2025–26" across every scheme.
    var budgetPeriodLine: String {
        let years = schemes.flatMap(\.years)
        guard let first = years.min(by: { $0.label < $1.label }),
              let last = years.max(by: { $0.label < $1.label }) else { return "" }
        return first == last ? first.fullLabel : "\(first.fullLabel) to \(last.fullLabel)"
    }

    /// Number of sessions in the longest attendance history — the span the
    /// dataset covers.
    var sessionsCovered: Int {
        mps.map(\.attendanceHistory.count).max() ?? 0
    }

    func billCount(at stage: BillStage) -> Int {
        bills.filter { $0.stage == stage }.count
    }
}

// MARK: - Supporting types

/// A dated step in one bill's passage, for activity feeds.
struct BillActivity: Identifiable, Hashable {
    let bill: Bill
    let event: StageEvent

    var id: String { "\(bill.id)-\(event.stage.rawValue)" }
}

/// A member on the record for a bill in one capacity.
struct BillParticipant: Identifiable, Hashable {
    let mp: MP
    let role: EngagementRole

    var id: String { "\(mp.id)-\(role.rawValue)" }
}

/// One entry in the Following tab's activity feed.
enum ActivityItem: Identifiable, Hashable {
    case stage(BillActivity)
    case speech(Speech)

    var id: String {
        switch self {
        case .stage(let activity): "stage-\(activity.id)"
        case .speech(let speech): "speech-\(speech.id)"
        }
    }

    var date: Date {
        switch self {
        case .stage(let activity): activity.event.date
        case .speech(let speech): speech.date
        }
    }
}

struct SearchResults: Equatable {
    var mps: [MP] = []
    var bills: [Bill] = []
    var schemes: [BudgetScheme] = []
    var speeches: [Speech] = []
    var committees: [Committee] = []

    var count: Int { mps.count + bills.count + schemes.count + speeches.count + committees.count }
    var isEmpty: Bool { count == 0 }
}

// MARK: - Previews

extension ParliamentStore {
    /// A store already filled with the bundled records, for SwiftUI previews.
    static var preview: ParliamentStore {
        let store = ParliamentStore(defaults: UserDefaults(suiteName: "preview") ?? .standard)
        store.useBundledData()
        store.followedBillIDs = [SampleData.bills[0].id, SampleData.bills[1].id]
        store.stageUpdates = [
            StageUpdate(billID: SampleData.bills[1].id, billTitle: SampleData.bills[1].title,
                        fromStage: BillStage.committee.rawValue, toStage: BillStage.passed.rawValue)
        ]
        return store
    }
}
