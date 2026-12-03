//
//  FollowLedger.swift
//  OpenParliament
//
//  What the device remembers between launches about the bills it follows:
//
//  • the followed IDs themselves, so offline mode opens with the same list;
//  • follows and unfollows made while offline, replayed to the server on the
//    next successful load;
//  • the stage each followed bill was at when last seen, so a change of
//    stage can be reported once — in the Following tab and as an alert.
//

import Foundation

/// A follow or unfollow that has not reached the server yet.
struct PendingFollow: Codable, Hashable {
    let billID: String
    let follow: Bool
}

/// A followed bill that moved to a new stage since the device last saw it.
struct StageUpdate: Identifiable, Hashable, Codable {
    let billID: String
    let billTitle: String
    let fromStage: Int
    let toStage: Int

    var id: String { "\(billID)-\(toStage)" }
    var from: BillStage { BillStage(rawValue: fromStage) ?? .introduced }
    var to: BillStage { BillStage(rawValue: toStage) ?? .introduced }

    /// "Moved from Committee to Passed."
    var summary: String { "Moved from \(from.title) to \(to.title)." }
}

struct FollowLedger {

    private enum Key {
        static let followed = "follows.ids"
        static let pending = "follows.pending"
        static let stages = "follows.lastSeenStages"
        static let updates = "follows.unreadUpdates"
    }

    let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - Followed IDs

    var followedIDs: [String] {
        get { defaults.stringArray(forKey: Key.followed) ?? [] }
        nonmutating set { defaults.set(newValue, forKey: Key.followed) }
    }

    // MARK: - Offline changes

    var pending: [PendingFollow] {
        get { decode([PendingFollow].self, forKey: Key.pending) ?? [] }
        nonmutating set { encode(newValue, forKey: Key.pending) }
    }

    /// Records the latest intent for a bill, replacing any earlier one.
    func enqueue(_ change: PendingFollow) {
        pending = pending.filter { $0.billID != change.billID } + [change]
    }

    func clearPending(billID: String) {
        pending = pending.filter { $0.billID != billID }
    }

    /// Applies follows and unfollows, in order, to a list of followed IDs.
    /// New follows go to the front, matching "most recently followed first".
    static func apply(_ changes: [PendingFollow], to ids: [String]) -> [String] {
        var result = ids
        for change in changes {
            result.removeAll { $0 == change.billID }
            if change.follow { result.insert(change.billID, at: 0) }
        }
        return result
    }

    // MARK: - Stage tracking

    /// Stage last seen for each followed bill, keyed by bill ID.
    var lastSeenStages: [String: Int] {
        get { decode([String: Int].self, forKey: Key.stages) ?? [:] }
        nonmutating set { encode(newValue, forKey: Key.stages) }
    }

    /// Updates not yet acknowledged in the Following tab.
    var unreadUpdates: [StageUpdate] {
        get { decode([StageUpdate].self, forKey: Key.updates) ?? [] }
        nonmutating set { encode(newValue, forKey: Key.updates) }
    }

    /// Compares followed bills against the stages last seen. A bill seen for
    /// the first time is recorded without being reported.
    static func changes(
        lastSeen: [String: Int],
        followed: [String],
        bills: [Bill]
    ) -> (updates: [StageUpdate], ledger: [String: Int]) {
        var ledger: [String: Int] = [:]
        var updates: [StageUpdate] = []
        for id in followed {
            guard let bill = bills.first(where: { $0.id == id }) else { continue }
            let current = bill.stage.rawValue
            if let previous = lastSeen[id], previous != current {
                updates.append(StageUpdate(billID: id, billTitle: bill.title, fromStage: previous, toStage: current))
            }
            ledger[id] = current
        }
        return (updates, ledger)
    }

    // MARK: - Coding

    private func decode<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private func encode<T: Encodable>(_ value: T, forKey key: String) {
        defaults.set(try? JSONEncoder().encode(value), forKey: key)
    }
}
