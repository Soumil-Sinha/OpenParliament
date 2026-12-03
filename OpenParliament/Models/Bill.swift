//
//  Bill.swift
//  OpenParliament
//

import Foundation

enum BillStage: Int, CaseIterable, Hashable, Identifiable, Comparable {
    case introduced = 0
    case committee
    case passed
    case enacted

    var id: Int { rawValue }

    static func < (lhs: BillStage, rhs: BillStage) -> Bool { lhs.rawValue < rhs.rawValue }

    var title: String {
        switch self {
        case .introduced: "Introduced"
        case .committee: "Committee"
        case .passed: "Passed"
        case .enacted: "Enacted"
        }
    }

    /// Sentence shown under the stepper describing where the bill stands.
    var statusLine: String {
        switch self {
        case .introduced: "Awaiting first reading."
        case .committee: "Under examination by a departmentally related standing committee."
        case .passed: "Passed by both Houses, awaiting assent."
        case .enacted: "Received assent and notified."
        }
    }

    /// Whether the bill is still moving through Parliament.
    var isPending: Bool { self != .enacted }
}

/// A dated step in a bill's passage.
struct StageEvent: Identifiable, Hashable {
    let stage: BillStage
    let date: Date
    let detail: String

    var id: Int { stage.rawValue }
}

struct Bill: Identifiable, Hashable {
    let id: String
    let title: String
    let billNumber: String        // "Bill No. 118 of 2025"
    let house: House
    let ministry: String
    let stage: BillStage
    /// Plain-language description, deliberately free of legislative jargon.
    let summary: String
    let keyPoints: [String]
    let stageHistory: [StageEvent]
    let linkedSchemeIDs: [String]

    var introducedOn: Date {
        stageHistory.first?.date ?? Date(timeIntervalSince1970: 0)
    }

    var latestEvent: StageEvent? { stageHistory.last }

    /// Date of the most recent step, used to order bills by activity.
    var lastActivity: Date { latestEvent?.date ?? introducedOn }

    /// The dated referral to a committee, if the bill has reached that stage.
    var committeeReferral: StageEvent? {
        stageHistory.first { $0.stage == .committee }
    }

    /// "Bill No. 118 of 2025 · Lok Sabha"
    var referenceLine: String { "\(billNumber) · \(house.rawValue)" }

    /// Free-text match across the fields shown in lists and on the detail
    /// screen.
    func matches(_ term: String) -> Bool {
        title.localizedCaseInsensitiveContains(term)
            || ministry.localizedCaseInsensitiveContains(term)
            || billNumber.localizedCaseInsensitiveContains(term)
            || stage.title.localizedCaseInsensitiveContains(term)
            || summary.localizedCaseInsensitiveContains(term)
            || keyPoints.contains { $0.localizedCaseInsensitiveContains(term) }
    }

    /// Plain-text summary for the share sheet.
    var shareText: String {
        var lines = [title, referenceLine, "Stage: \(stage.title) — \(stage.statusLine)", "", summary]
        if !keyPoints.isEmpty {
            lines.append("")
            lines.append(contentsOf: keyPoints.map { "• \($0)" })
        }
        lines.append("")
        lines.append("Shared from OpenParliament (illustrative dataset).")
        return lines.joined(separator: "\n")
    }
}
