//
//  BillListView.swift
//  OpenParliament
//

import SwiftUI

struct BillListView: View {
    @Environment(ParliamentStore.self) private var store
    @State private var query = ""
    @State private var stage: BillStage?
    @State private var house: House?
    @State private var sort: BillSortOption = .activity

    private var results: [Bill] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let matched = store.bills.filter { bill in
            (trimmed.isEmpty || bill.matches(trimmed))
                && (stage == nil || bill.stage == stage)
                && (house == nil || bill.house == house)
        }
        return sort.apply(to: matched)
    }

    private var isFiltered: Bool { stage != nil || house != nil }

    var body: some View {
        NavigationStack {
            Group {
                if results.isEmpty {
                    if query.isEmpty {
                        ContentUnavailableView {
                            Label("No bills match", systemImage: "line.3.horizontal.decrease.circle")
                        } description: {
                            Text("No bill in the dataset fits the selected stage and House.")
                        } actions: {
                            Button("Clear filters", action: clearFilters)
                        }
                    } else {
                        ContentUnavailableView.search(text: query)
                    }
                } else {
                    list
                }
            }
            .navigationTitle("Bills")
            .searchable(text: $query, prompt: "Title, ministry, number or stage")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort by", selection: $sort) {
                            ForEach(BillSortOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        Section("Stage") {
                            Picker("Stage", selection: $stage) {
                                Text("Every stage").tag(BillStage?.none)
                                ForEach(BillStage.allCases) { stage in
                                    Text(stage.title).tag(BillStage?.some(stage))
                                }
                            }
                        }
                        Section("Introduced in") {
                            Picker("House", selection: $house) {
                                Text("Either House").tag(House?.none)
                                ForEach(House.allCases) { house in
                                    Text(house.rawValue).tag(House?.some(house))
                                }
                            }
                        }
                        if isFiltered {
                            Button("Clear filters", systemImage: "xmark.circle", action: clearFilters)
                        }
                    } label: {
                        Label("Sort and filter", systemImage: isFiltered
                              ? "line.3.horizontal.decrease.circle.fill"
                              : "line.3.horizontal.decrease.circle")
                    }
                    .accessibilityIdentifier("bills.sortFilter")
                }
            }
            .parliamentDestinations()
        }
    }

    private var list: some View {
        List {
            Section {
                ForEach(results) { bill in
                    NavigationLink(value: bill) {
                        BillRow(bill: bill)
                    }
                }
            } header: {
                SectionHeader(stage.map { "Bills · \($0.title)" } ?? "Bills before Parliament")
            } footer: {
                Text("\(results.count) of \(store.bills.count) bills · \(sort.footnote)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 6)
                    .padding(.bottom, 12)
            }
        }
        .listStyle(.plain)
        .refreshable { await store.load() }
    }

    private func clearFilters() {
        stage = nil
        house = nil
    }
}

// MARK: - Sorting

enum BillSortOption: String, CaseIterable, Identifiable {
    case activity = "Recent activity"
    case introduced = "Date introduced"
    case stage = "Stage"
    case title = "Title"

    var id: String { rawValue }

    var footnote: String {
        switch self {
        case .activity: "sorted by most recent legislative activity."
        case .introduced: "newest introductions first."
        case .stage: "furthest along first."
        case .title: "sorted by title."
        }
    }

    func apply(to bills: [Bill]) -> [Bill] {
        switch self {
        case .activity: bills.sorted { $0.lastActivity > $1.lastActivity }
        case .introduced: bills.sorted { $0.introducedOn > $1.introducedOn }
        case .stage: bills.sorted { ($0.stage, $0.lastActivity) > ($1.stage, $1.lastActivity) }
        case .title: bills.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        }
    }
}

#Preview {
    BillListView()
        .environment(ParliamentStore.preview)
}
