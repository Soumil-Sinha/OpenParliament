//
//  ParliamentStoreTests.swift
//  OpenParliamentTests
//
//  Joins, aggregates, search, offline follows and stage-change tracking.
//  Every store gets its own UserDefaults suite so tests never share state.
//

import Foundation
import Testing
@testable import OpenParliament

@MainActor
@Suite("ParliamentStore")
struct ParliamentStoreTests {

    private func makeDefaults() -> UserDefaults {
        UserDefaults(suiteName: "store-tests-\(UUID().uuidString)")!
    }

    private func offlineStore(_ defaults: UserDefaults? = nil) -> ParliamentStore {
        let store = ParliamentStore(defaults: defaults ?? makeDefaults())
        store.useBundledData()
        return store
    }

    private func bill(_ id: String) -> Bill {
        SampleData.bills.first { $0.id == id }!
    }

    // MARK: - Loading

    @Test func bundledDataFillsTheStore() {
        let store = offlineStore()
        #expect(store.hasContent)
        #expect(store.source == .bundled)
        #expect(store.phase == .ready)
        #expect(store.mps.count == SampleData.mps.count)
        #expect(store.committees.count == Set(SampleData.mps.flatMap(\.committees)).count)
        #expect(store.sessionsCovered == Fixture.sessionLabels.count)
    }

    @Test func unreachableServerFailsTheFirstLoad() async {
        let api = ParliamentAPI(baseURL: URL(string: "http://127.0.0.1:9")!)
        let store = ParliamentStore(api: api, defaults: makeDefaults())
        await store.load()
        guard case .failed = store.phase else {
            Issue.record("Expected .failed, got \(store.phase)")
            return
        }
        #expect(!store.hasContent)
    }

    @Test func failedRefreshKeepsRecordsAndRaisesANotice() async {
        let api = ParliamentAPI(baseURL: URL(string: "http://127.0.0.1:9")!)
        let store = ParliamentStore(api: api, defaults: makeDefaults())
        store.useBundledData()
        await store.load()
        #expect(store.phase == .ready)
        #expect(store.hasContent)
        #expect(store.notice != nil)
    }

    // MARK: - Joins

    @Test func speakersAreDistinctAndMostRecentFirst() {
        let store = offlineStore()
        let speakers = store.speakers(onBill: "bill-health")
        #expect(Set(speakers.map(\.id)).count == speakers.count)
        #expect(speakers.first?.id == "mp-bhattacharya" || speakers.first?.id == "mp-menon")
    }

    @Test func schemesAndBillsLinkBothWays() {
        let store = offlineStore()
        let rivers = store.linkedBills(forScheme: "scheme-rivers").map(\.id)
        #expect(Set(rivers) == ["bill-water", "bill-urban"])
        #expect(store.linkedSchemes(for: bill("bill-urban")).count == 2)
        #expect(store.linkedBills(forScheme: "scheme-nutrition").isEmpty)
    }

    @Test func billsResolveTheirCommittee() throws {
        let store = offlineStore()
        let committee = try #require(store.committee(for: bill("bill-water")))
        #expect(committee.name == "Standing Committee on Water Resources")
        #expect(committee.kind == .departmental)
        #expect(store.billsReferred(to: committee).map(\.id) == ["bill-water"])
        #expect(store.members(of: committee).map(\.id).contains("mp-bora"))
        #expect(store.committee(for: bill("bill-grid")) == nil)
    }

    @Test func sponsorsComeBeforeCommitteeMembers() {
        let store = offlineStore()
        let participants = store.sponsorsAndCommittee(forBill: "bill-msme")
        #expect(participants.map(\.role) == [.sponsor, .coSponsor, .committeeMember])
        #expect(participants.first?.mp.id == "mp-chauhan")
        #expect(store.sponsor(ofBill: "bill-water")?.id == "mp-bora")
    }

    @Test func partiesAccountForEveryMember() {
        let store = offlineStore()
        let total = store.parties.reduce(0) { $0 + store.members(of: $1).count }
        #expect(total == store.mps.count)
        let counts = store.parties.map { store.members(of: $0).count }
        #expect(counts == counts.sorted(by: >))
        #expect(!store.billsAuthored(by: .nationalProgressive).isEmpty)
    }

    @Test func activityIsNewestFirst() {
        let store = offlineStore()
        let dates = store.stageActivity.map(\.event.date)
        #expect(dates == dates.sorted(by: >))
        #expect(store.stageActivity.count == SampleData.bills.reduce(0) { $0 + $1.stageHistory.count })
    }

    @Test func aggregatesAddUp() {
        let store = offlineStore()
        let allocation = SampleData.schemes.reduce(0) { $0 + $1.totalAllocation }
        #expect(store.totalAllocation == allocation)
        #expect(store.overallUtilisation > 0 && store.overallUtilisation < 100)
        #expect(store.budgetPeriodLine == "2021–22 to 2025–26")
        #expect(BillStage.allCases.reduce(0) { $0 + store.billCount(at: $1) } == store.bills.count)
    }

    // MARK: - Search

    @Test func searchSpansEveryKind() {
        let store = offlineStore()
        let results = store.search("water")
        #expect(results.bills.contains { $0.id == "bill-water" })
        #expect(results.committees.contains { $0.name == "Standing Committee on Water Resources" })
        #expect(!results.speeches.isEmpty)
    }

    @Test func searchRequiresEveryWord() {
        let store = offlineStore()
        let narrow = store.search("Raghavan diagnostic")
        #expect(!narrow.speeches.isEmpty)
        #expect(narrow.speeches.allSatisfy { $0.mpID == "mp-raghavan" })
        #expect(store.search("zzz-no-such-term").isEmpty)
        #expect(store.search("   ").isEmpty)
    }

    @Test func searchFindsMembersByCommitteeAndHouse() {
        let store = offlineStore()
        #expect(store.search("Rajya Sabha").mps.count == store.mps.filter { $0.house == .rajyaSabha }.count)
        #expect(store.search("Kerala").mps.map(\.id).sorted() == ["mp-menon", "mp-raghavan"])
    }

    // MARK: - Offline follows

    @Test func offlineFollowsPersistAndQueue() async {
        let defaults = makeDefaults()
        let store = offlineStore(defaults)
        await store.setFollowing(true, bill: bill("bill-gig"))
        await store.setFollowing(true, bill: bill("bill-water"))
        #expect(store.followedBillIDs == ["bill-water", "bill-gig"])
        #expect(store.pendingFollowCount == 2)

        // A fresh launch, still offline, opens with the same list.
        let relaunched = offlineStore(defaults)
        #expect(relaunched.followedBillIDs == ["bill-water", "bill-gig"])

        await relaunched.setFollowing(false, bill: bill("bill-gig"))
        #expect(relaunched.followedBillIDs == ["bill-water"])
        #expect(relaunched.pendingFollowCount == 2)
        #expect(FollowLedger(defaults: defaults).pending.contains(PendingFollow(billID: "bill-gig", follow: false)))
    }

    @Test func pendingChangesApplyInOrder() {
        let changes = [
            PendingFollow(billID: "a", follow: true),
            PendingFollow(billID: "b", follow: true),
            PendingFollow(billID: "c", follow: false)
        ]
        #expect(FollowLedger.apply(changes, to: ["c", "d"]) == ["b", "a", "d"])
        #expect(FollowLedger.apply([], to: ["x"]) == ["x"])
    }

    // MARK: - Stage changes

    @Test func stageChangesAreReportedOnce() {
        let bills = SampleData.bills
        let first = FollowLedger.changes(lastSeen: [:], followed: ["bill-water"], bills: bills)
        #expect(first.updates.isEmpty)
        #expect(first.ledger["bill-water"] == BillStage.passed.rawValue)

        let moved = FollowLedger.changes(lastSeen: ["bill-water": BillStage.committee.rawValue],
                                         followed: ["bill-water"], bills: bills)
        #expect(moved.updates.count == 1)
        #expect(moved.updates.first?.from == .committee)
        #expect(moved.updates.first?.to == .passed)
        #expect(moved.updates.first?.summary == "Moved from Committee to Passed.")

        let again = FollowLedger.changes(lastSeen: moved.ledger, followed: ["bill-water"], bills: bills)
        #expect(again.updates.isEmpty)
    }

    @Test func simulatedStageChangeRaisesAnUpdate() async {
        let store = offlineStore()
        var reported: [StageUpdate] = []
        store.onStageUpdates = { reported += $0 }

        #expect(store.simulateStageChange() == false)   // nothing followed yet
        await store.setFollowing(true, bill: bill("bill-health"))
        #expect(store.simulateStageChange())
        #expect(store.stageUpdates.count == 1)
        #expect(store.update(for: bill("bill-health"))?.to == .enacted)
        #expect(reported.map(\.billID) == ["bill-health"])

        store.acknowledgeStageUpdates()
        #expect(store.stageUpdates.isEmpty)
    }

    @Test func unfollowingClearsItsUpdate() async {
        let store = offlineStore()
        await store.setFollowing(true, bill: bill("bill-mining"))
        store.simulateStageChange()
        #expect(!store.stageUpdates.isEmpty)
        await store.setFollowing(false, bill: bill("bill-mining"))
        #expect(store.stageUpdates.isEmpty)
    }

    @Test func followerCountsNeedTheServer() {
        let store = offlineStore()
        #expect(store.followerCount(for: bill("bill-dpdp")) == nil)
    }
}
