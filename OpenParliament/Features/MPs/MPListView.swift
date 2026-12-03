//
//  MPListView.swift
//  OpenParliament
//

import SwiftUI

struct MPListView: View {
    @Environment(ParliamentStore.self) private var store
    @State private var query = ""
    @State private var sort: MPSortOption = .name
    @State private var house: House?
    @State private var party: Party?

    private var results: [MP] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let matched = store.mps.filter { mp in
            (trimmed.isEmpty || mp.matches(trimmed))
                && (house == nil || mp.house == house)
                && (party == nil || mp.party == party)
        }
        return sort.apply(to: matched)
    }

    private var isFiltered: Bool { house != nil || party != nil }

    var body: some View {
        NavigationStack {
            Group {
                if results.isEmpty {
                    if query.isEmpty {
                        ContentUnavailableView {
                            Label("No members match", systemImage: "line.3.horizontal.decrease.circle")
                        } description: {
                            Text("No member fits the selected House and party.")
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
            .navigationTitle("MPs")
            .searchable(text: $query, prompt: "Name, constituency, state or party")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort by", selection: $sort) {
                            ForEach(MPSortOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        Section("House") {
                            Picker("House", selection: $house) {
                                Text("Both Houses").tag(House?.none)
                                ForEach(House.allCases) { house in
                                    Text(house.rawValue).tag(House?.some(house))
                                }
                            }
                        }
                        Section("Party") {
                            Picker("Party", selection: $party) {
                                Text("All parties").tag(Party?.none)
                                ForEach(Party.allCases) { party in
                                    Text(party.rawValue).tag(Party?.some(party))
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
                    .accessibilityIdentifier("mps.sortFilter")
                }
            }
            .parliamentDestinations()
        }
    }

    private var list: some View {
        List {
            Section {
                ForEach(results) { mp in
                    NavigationLink(value: mp) {
                        MPRow(mp: mp)
                    }
                }
            } header: {
                SectionHeader(headerTitle)
            } footer: {
                Text("\(results.count) of \(store.mps.count) members · attendance is the mean across the sessions each member has sat in, up to the last \(store.sessionsCovered).")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 6)
                    .padding(.bottom, 12)
            }
        }
        .listStyle(.plain)
        .refreshable { await store.load() }
    }

    private var headerTitle: String {
        switch (house, party) {
        case (nil, nil): "Members"
        case (let house?, nil): "Members · \(house.rawValue)"
        case (nil, let party?): "Members · \(party.abbreviation)"
        case (let house?, let party?): "Members · \(house.abbreviation) · \(party.abbreviation)"
        }
    }

    private func clearFilters() {
        house = nil
        party = nil
    }
}

// MARK: - Sorting

enum MPSortOption: String, CaseIterable, Identifiable {
    case name = "Name"
    case attendance = "Attendance"
    case questions = "Questions asked"
    case constituency = "Constituency"

    var id: String { rawValue }

    func apply(to mps: [MP]) -> [MP] {
        switch self {
        case .name: mps.sorted { $0.name < $1.name }
        case .attendance: mps.sorted { $0.attendance > $1.attendance }
        case .questions: mps.sorted { $0.questionsAsked > $1.questionsAsked }
        case .constituency: mps.sorted { $0.constituencyLine < $1.constituencyLine }
        }
    }
}

#Preview {
    MPListView()
        .environment(ParliamentStore.preview)
}
