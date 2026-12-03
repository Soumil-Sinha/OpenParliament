//
//  CommitteeListView.swift
//  OpenParliament
//

import SwiftUI

/// Every committee members in the dataset sit on, grouped by kind.
struct CommitteeListView: View {
    @Environment(ParliamentStore.self) private var store
    @State private var query = ""

    private var filtered: [Committee] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return store.committees }
        return store.committees.filter { $0.name.localizedCaseInsensitiveContains(trimmed) }
    }

    var body: some View {
        Group {
            if filtered.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                List {
                    ForEach(CommitteeKind.allCases, id: \.self) { kind in
                        let committees = filtered.filter { $0.kind == kind }
                        if !committees.isEmpty {
                            Section {
                                ForEach(committees) { committee in
                                    NavigationLink(value: committee) {
                                        CommitteeRow(committee: committee)
                                    }
                                }
                            } header: {
                                SectionHeader(kind.rawValue)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Committees")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: "Committee name")
    }
}

#Preview {
    NavigationStack {
        CommitteeListView()
            .parliamentDestinations()
    }
    .environment(ParliamentStore.preview)
}
