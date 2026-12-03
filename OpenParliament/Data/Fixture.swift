//
//  Fixture.swift
//  OpenParliament
//
//  Small builders shared by the sample fixture files.
//

import Foundation

enum Fixture {

    /// Deterministic date builder — the fixtures must not depend on "now".
    static func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = 12
        return Calendar(identifier: .gregorian).date(from: components)
            ?? Date(timeIntervalSince1970: 0)
    }

    /// Session labels, oldest first, shared by every member's attendance history.
    static let sessionLabels: [(name: String, short: String)] = [
        ("Budget 2022", "22B"),
        ("Monsoon 2022", "22M"),
        ("Winter 2022", "22W"),
        ("Budget 2023", "23B"),
        ("Monsoon 2023", "23M"),
        ("Winter 2023", "23W"),
        ("Budget 2024", "24B"),
        ("Monsoon 2024", "24M"),
        ("Winter 2024", "24W"),
        ("Budget 2025", "25B"),
        ("Monsoon 2025", "25M"),
        ("Winter 2025", "25W")
    ]

    /// Pairs a run of percentages with the most recent `sessionLabels`, oldest
    /// first. A member who joined part-way through passes fewer values, and
    /// they line up with the latest sessions.
    static func attendance(_ values: [Double]) -> [SessionAttendance] {
        zip(sessionLabels.suffix(values.count), values).map { label, value in
            SessionAttendance(session: label.name, shortLabel: label.short, attendance: value)
        }
    }

    /// Financial-year spend, keyed by the year the financial year ends in:
    /// `year(2025, 13_000, 12_180)` is 2024–25.
    static func year(_ endingIn: Int, _ allocation: Double, _ actual: Double) -> FiscalYearSpend {
        let suffix = String(format: "%02d", endingIn % 100)
        return FiscalYearSpend(
            label: "FY\(suffix)",
            fullLabel: "\(endingIn - 1)–\(suffix)",
            allocation: allocation,
            actual: actual
        )
    }
}
