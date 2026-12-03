//
//  BudgetScheme.swift
//  OpenParliament
//

import Foundation

struct FiscalYearSpend: Identifiable, Hashable {
    let label: String       // "FY25"
    let fullLabel: String   // "2024–25"
    let allocation: Double  // ₹ crore
    let actual: Double      // ₹ crore

    var id: String { label }

    var utilisation: Double {
        allocation > 0 ? (actual / allocation) * 100 : 0
    }
}

enum SpendSeries: String, CaseIterable, Hashable {
    case allocation = "Allocation"
    case actual = "Actual"
}

/// Flattened point consumed by the grouped bar chart.
struct SpendPoint: Identifiable, Hashable {
    let yearLabel: String
    let series: SpendSeries
    let amount: Double

    var id: String { "\(yearLabel)-\(series.rawValue)" }
}

/// A finding lifted from a Comptroller and Auditor General report. Presented
/// as a neutral note, not as an alarm.
struct CAGFinding: Hashable {
    let reference: String   // "CAG Report No. 9 of 2025, Para 4.7"
    let note: String
}

struct BudgetScheme: Identifiable, Hashable {
    let id: String
    let name: String
    let sector: String
    let ministry: String
    let summary: String
    let years: [FiscalYearSpend]
    let cagFinding: CAGFinding?

    var totalAllocation: Double { years.reduce(0) { $0 + $1.allocation } }
    var totalActual: Double { years.reduce(0) { $0 + $1.actual } }
    var unspent: Double { totalAllocation - totalActual }

    var utilisation: Double {
        totalAllocation > 0 ? (totalActual / totalAllocation) * 100 : 0
    }

    var latestYear: FiscalYearSpend? { years.last }

    /// "2021–22 to 2025–26", or a single year's label.
    var periodLine: String {
        guard let first = years.first, let last = years.last else { return "No years recorded" }
        return first == last ? first.fullLabel : "\(first.fullLabel) to \(last.fullLabel)"
    }

    /// "5 years"
    var yearsCaption: String {
        years.count == 1 ? "1 year" : "\(years.count) years"
    }

    var spendPoints: [SpendPoint] {
        years.flatMap { year in
            [
                SpendPoint(yearLabel: year.label, series: .allocation, amount: year.allocation),
                SpendPoint(yearLabel: year.label, series: .actual, amount: year.actual)
            ]
        }
    }

    func matches(_ term: String) -> Bool {
        name.localizedCaseInsensitiveContains(term)
            || sector.localizedCaseInsensitiveContains(term)
            || ministry.localizedCaseInsensitiveContains(term)
            || summary.localizedCaseInsensitiveContains(term)
    }

    var shareText: String {
        [
            name,
            "\(sector) · \(ministry)",
            "",
            "Allocated \(totalAllocation.croreFormatted), spent \(totalActual.croreFormatted) (\(utilisation.percentWhole) utilised), \(periodLine).",
            cagFinding.map { "\nAudit: \($0.note) (\($0.reference))" } ?? "",
            "",
            "Shared from OpenParliament (illustrative dataset)."
        ].joined(separator: "\n")
    }
}
