//
//  GlossaryView.swift
//  OpenParliament
//

import SwiftUI

/// Plain-language definitions of the terms the app uses.
struct GlossaryView: View {
    @State private var query = ""

    private var filtered: [GlossaryTerm] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return GlossaryTerm.all }
        return GlossaryTerm.all.filter {
            $0.term.localizedCaseInsensitiveContains(trimmed) || $0.definition.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var body: some View {
        Group {
            if filtered.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                List {
                    ForEach(GlossaryTerm.Category.allCases, id: \.self) { group in
                        let terms = filtered.filter { $0.group == group }
                        if !terms.isEmpty {
                            Section {
                                ForEach(terms) { term in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(term.term)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                        Text(term.definition)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    .padding(.vertical, 4)
                                    .accessibilityElement(children: .combine)
                                }
                            } header: {
                                SectionHeader(group.rawValue)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Glossary")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: "Find a term")
    }
}

struct GlossaryTerm: Identifiable {
    enum Category: String, CaseIterable {
        case houses = "Parliament"
        case procedure = "On the floor"
        case legislation = "Legislation"
        case money = "Money and audit"
    }

    let term: String
    let definition: String
    let group: Category

    var id: String { term }

    static let all: [GlossaryTerm] = {
        let houses = House.allCases.map { GlossaryTerm(term: $0.rawValue, definition: $0.explanation, group: .houses) }
        let committees = CommitteeKind.allCases.map {
            GlossaryTerm(term: $0.rawValue, definition: $0.explanation, group: .houses)
        }
        let procedure = SpeechKind.allCases
            .filter { $0 != .other }
            .map { GlossaryTerm(term: $0.rawValue, definition: $0.explanation, group: .procedure) }
        let stages = BillStage.allCases.map {
            GlossaryTerm(term: "Stage: \($0.title)", definition: $0.statusLine, group: .legislation)
        }
        return houses + committees + [
            GlossaryTerm(term: "Session", definition: "A sitting period of Parliament. There are usually three a year: Budget (February–April), Monsoon (July–August) and Winter (November–December).", group: .houses),
            GlossaryTerm(term: "Attendance", definition: "The share of a session's sittings a member signed the attendance register for. Ministers and the presiding officers are not required to sign.", group: .houses)
        ] + procedure + stages + [
            GlossaryTerm(term: "Sponsor", definition: "The member who introduces a bill and pilots it through the House.", group: .legislation),
            GlossaryTerm(term: "Co-sponsor", definition: "A member who puts their name to a bill alongside its sponsor.", group: .legislation),
            GlossaryTerm(term: "First reading", definition: "The introduction of a bill, when its title is read and leave to introduce it is granted.", group: .legislation),
            GlossaryTerm(term: "Assent", definition: "The President's approval of a bill passed by both Houses, after which it becomes an Act and is notified in the Gazette.", group: .legislation),
            GlossaryTerm(term: "₹ crore", definition: "Ten million rupees. Budget figures in the app are in crore: ₹13,000 Cr is ₹130 billion.", group: .money),
            GlossaryTerm(term: "Allocation", definition: "The amount provided for a scheme in the budget estimates for a financial year.", group: .money),
            GlossaryTerm(term: "Actual expenditure", definition: "What was really spent, as recorded in the appropriation accounts after the year closes.", group: .money),
            GlossaryTerm(term: "Financial year", definition: "April to March. FY25 is the year from April 2024 to March 2025, shown as 2024–25.", group: .money),
            GlossaryTerm(term: "Supplementary grant", definition: "Extra money voted during the year when an allocation proves too small, which is why spending can exceed 100 per cent of the original allocation.", group: .money),
            GlossaryTerm(term: "CAG", definition: "The Comptroller and Auditor General of India, who audits the accounts of the Union and the states and reports to Parliament.", group: .money),
            GlossaryTerm(term: "Utilisation certificate", definition: "A statement from the body that received a grant confirming how it was spent. Pending certificates are a common audit observation.", group: .money)
        ]
    }()
}

#Preview {
    NavigationStack {
        GlossaryView()
    }
}
