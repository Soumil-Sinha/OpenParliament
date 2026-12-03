//
//  Committee.swift
//  OpenParliament
//
//  Committees are not stored as records of their own: a committee exists in
//  the dataset because members sit on it. Everything here is derived from the
//  committee's name, and `ParliamentStore` joins it to members and bills.
//

import Foundation

enum CommitteeKind: String, CaseIterable, Hashable {
    case departmental = "Departmentally related standing committee"
    case financial = "Financial committee"
    case other = "Parliamentary committee"

    var shortTitle: String {
        switch self {
        case .departmental: "Standing committee"
        case .financial: "Financial committee"
        case .other: "Other committee"
        }
    }

    var explanation: String {
        switch self {
        case .departmental:
            "Examines the bills, demands for grants and annual reports of the ministries it shadows. Bills are referred to it after introduction, and its report is tabled before the House takes the bill up for passage."
        case .financial:
            "Scrutinises how public money is spent after the event — through the accounts, the audit reports of the Comptroller and Auditor General, and the working of public undertakings."
        case .other:
            "Oversees a specific function of the House, such as the rules framed by ministries under Acts of Parliament or petitions from the public."
        }
    }
}

struct Committee: Identifiable, Hashable {
    let name: String

    var id: String { name }

    private static let financialCommittees: Set<String> = [
        "Public Accounts Committee",
        "Committee on Estimates",
        "Committee on Public Undertakings"
    ]

    var kind: CommitteeKind {
        if Self.financialCommittees.contains(name) { return .financial }
        if name.hasPrefix("Standing Committee on ") { return .departmental }
        return .other
    }

    /// "Health & Family Welfare" for "Standing Committee on Health & Family
    /// Welfare"; other names are already short.
    var shortName: String {
        for prefix in ["Standing Committee on ", "Committee on "] where name.hasPrefix(prefix) {
            return String(name.dropFirst(prefix.count))
        }
        return name
    }
}
