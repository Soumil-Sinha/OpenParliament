//
//  BudgetListView.swift
//  OpenParliament
//

import SwiftUI

struct BudgetListView: View {
    @Environment(ParliamentStore.self) private var store
    @State private var query = ""
    @State private var sort: SchemeSortOption = .allocation
    @State private var auditedOnly = false

    private var results: [BudgetScheme] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let matched = store.schemes.filter { scheme in
            (trimmed.isEmpty || scheme.matches(trimmed)) && (!auditedOnly || scheme.cagFinding != nil)
        }
        return sort.apply(to: matched)
    }

    var body: some View {
        NavigationStack {
            Group {
                if results.isEmpty {
                    ContentUnavailableView.search(text: query)
                } else {
                    list
                }
            }
            .navigationTitle("Budget")
            .searchable(text: $query, prompt: "Scheme, sector or ministry")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort by", selection: $sort) {
                            ForEach(SchemeSortOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        Toggle("With audit observations only", systemImage: "doc.text", isOn: $auditedOnly)
                    } label: {
                        Label("Sort and filter", systemImage: auditedOnly
                              ? "line.3.horizontal.decrease.circle.fill"
                              : "line.3.horizontal.decrease.circle")
                    }
                    .accessibilityIdentifier("budget.sortFilter")
                }
            }
            .parliamentDestinations()
        }
    }

    private var list: some View {
        List {
            Section {
                StatRow {
                    StatTile(value: store.totalAllocation.croreFormatted, label: "Allocated", caption: "All schemes")
                    StatTile(value: store.totalActual.croreFormatted, label: "Spent", emphasized: true,
                             caption: "\(store.overallUtilisation.percentWhole) utilised")
                    StatTile(value: (store.totalAllocation - store.totalActual).croreFormatted, label: "Unspent",
                             caption: "\(store.schemes.filter { $0.cagFinding != nil }.count) audit notes")
                }
                .padding(.vertical, 4)
                .listRowSeparator(.hidden)
            } header: {
                SectionHeader("Totals")
            }

            Section {
                ForEach(results) { scheme in
                    NavigationLink(value: scheme) {
                        SchemeRow(scheme: scheme)
                    }
                }
            } header: {
                SectionHeader(auditedOnly ? "Schemes with audit observations" : "Schemes")
            } footer: {
                Text("\(results.count) of \(store.schemes.count) schemes · \(store.budgetPeriodLine) · \(sort.footnote)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .padding(.top, 6)
                    .padding(.bottom, 12)
            }
        }
        .listStyle(.plain)
        .refreshable { await store.load() }
    }
}

// MARK: - Sorting

enum SchemeSortOption: String, CaseIterable, Identifiable {
    case allocation = "Largest allocation"
    case utilisationLow = "Lowest utilisation"
    case utilisationHigh = "Highest utilisation"
    case unspent = "Most unspent"
    case name = "Name"

    var id: String { rawValue }

    var footnote: String {
        switch self {
        case .allocation: "largest first."
        case .utilisationLow: "least utilised first."
        case .utilisationHigh: "most utilised first."
        case .unspent: "most unspent first."
        case .name: "by name."
        }
    }

    func apply(to schemes: [BudgetScheme]) -> [BudgetScheme] {
        switch self {
        case .allocation: schemes.sorted { $0.totalAllocation > $1.totalAllocation }
        case .utilisationLow: schemes.sorted { $0.utilisation < $1.utilisation }
        case .utilisationHigh: schemes.sorted { $0.utilisation > $1.utilisation }
        case .unspent: schemes.sorted { $0.unspent > $1.unspent }
        case .name: schemes.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        }
    }
}

#Preview {
    BudgetListView()
        .environment(ParliamentStore.preview)
}
