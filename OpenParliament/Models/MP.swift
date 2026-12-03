//
//  MP.swift
//  OpenParliament
//

import Foundation

/// Sitting attendance recorded for one parliamentary session.
struct SessionAttendance: Identifiable, Hashable {
    let session: String      // "Budget 2023"
    let shortLabel: String   // "23B"
    let attendance: Double   // 0...100

    var id: String { session }
}

enum EngagementRole: String, Hashable, CaseIterable {
    case sponsor = "Sponsor"
    case coSponsor = "Co-sponsor"
    case committeeMember = "Committee member"
    case debated = "Spoke in debate"

    /// Roles that put a member on the record as an author of the bill.
    var isAuthorship: Bool {
        self == .sponsor || self == .coSponsor
    }

    /// Display order when a member holds several roles on one bill.
    var rank: Int {
        switch self {
        case .sponsor: 0
        case .coSponsor: 1
        case .committeeMember: 2
        case .debated: 3
        }
    }
}

struct BillEngagement: Identifiable, Hashable {
    let billID: String
    let role: EngagementRole

    var id: String { "\(billID)-\(role.rawValue)" }
}

struct MP: Identifiable, Hashable {
    let id: String
    let name: String
    /// Lok Sabha seat. Rajya Sabha members represent a whole state, so for
    /// them this is the state's name.
    let constituency: String
    let state: String
    let party: Party
    let house: House
    let firstElected: Int
    let committees: [String]
    let questionsAsked: Int
    let attendanceHistory: [SessionAttendance]
    let engagements: [BillEngagement]

    /// Mean sitting attendance across every recorded session.
    var attendance: Double {
        guard !attendanceHistory.isEmpty else { return 0 }
        let total = attendanceHistory.reduce(0) { $0 + $1.attendance }
        return total / Double(attendanceHistory.count)
    }

    var firstSession: SessionAttendance? { attendanceHistory.first }
    var latestSession: SessionAttendance? { attendanceHistory.last }

    /// Change in attendance between the first and the most recent session.
    var attendanceTrend: Double {
        guard let first = attendanceHistory.first, let last = attendanceHistory.last else { return 0 }
        return last.attendance - first.attendance
    }

    /// "Thiruvananthapuram, Kerala" — or "Represents Kerala" for a Rajya Sabha
    /// member, who has no single constituency.
    var constituencyLine: String {
        house == .rajyaSabha || constituency == state
            ? "Represents \(state)"
            : "\(constituency), \(state)"
    }

    /// Bill IDs this member is on the record for, each once, in the order the
    /// engagements were recorded.
    var engagedBillIDs: [String] {
        var seen = Set<String>()
        return engagements.compactMap { seen.insert($0.billID).inserted ? $0.billID : nil }
    }

    /// Every role this member holds on a bill, most significant first.
    func roles(onBill billID: String) -> [EngagementRole] {
        engagements
            .filter { $0.billID == billID }
            .map(\.role)
            .sorted { $0.rank < $1.rank }
    }

    /// Bills this member sponsored or co-sponsored.
    var authoredBillIDs: [String] {
        engagements.filter { $0.role.isAuthorship }.map(\.billID)
    }

    /// Free-text match across the fields shown in the row and profile.
    func matches(_ term: String) -> Bool {
        name.localizedCaseInsensitiveContains(term)
            || constituency.localizedCaseInsensitiveContains(term)
            || state.localizedCaseInsensitiveContains(term)
            || party.rawValue.localizedCaseInsensitiveContains(term)
            || party.abbreviation.localizedCaseInsensitiveContains(term)
            || house.rawValue.localizedCaseInsensitiveContains(term)
            || committees.contains { $0.localizedCaseInsensitiveContains(term) }
    }

    /// Plain-text summary for the share sheet.
    var shareText: String {
        [
            name,
            "\(party.rawValue) · \(house.rawValue) · \(constituencyLine)",
            "Attendance \(attendance.percentWhole) across \(attendanceHistory.count) sessions · \(questionsAsked) questions asked since \(firstElected).",
            "",
            "Shared from OpenParliament (illustrative dataset)."
        ].joined(separator: "\n")
    }

    /// Initials for the avatar: "Ananya Raghavan" → "AR".
    var initials: String {
        let words = name.split(separator: " ").filter { $0.first?.isLetter == true }
        let letters = [words.first, words.count > 1 ? words.last : nil].compactMap { $0?.first }
        return String(letters).uppercased()
    }
}
