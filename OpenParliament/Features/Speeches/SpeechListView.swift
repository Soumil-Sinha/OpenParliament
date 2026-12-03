//
//  SpeechListView.swift
//  OpenParliament
//

import SwiftUI

/// Every intervention on record, searchable across topic, text and speaker,
/// and filterable by procedure.
struct SpeechListView: View {
    @Environment(ParliamentStore.self) private var store
    @State private var query = ""
    @State private var kind: SpeechKind?

    /// Procedures that actually occur in the dataset, in declaration order.
    private var kindsPresent: [SpeechKind] {
        SpeechKind.allCases.filter { kind in store.speeches.contains { $0.kind == kind } }
    }

    private var results: [Speech] {
        let base = query.trimmingCharacters(in: .whitespaces).isEmpty
            ? store.speeches.sorted { $0.date > $1.date }
            : store.search(query).speeches
        return base.filter { kind == nil || $0.kind == kind }
    }

    var body: some View {
        Group {
            if results.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                List {
                    Section {
                        ForEach(results) { speech in
                            NavigationLink(value: speech) {
                                SpeechRow(
                                    speech: speech,
                                    speakerName: store.mp(id: speech.mpID)?.name,
                                    billTitle: speech.billID.flatMap { store.bill(id: $0)?.title }
                                )
                            }
                        }
                    } header: {
                        SectionHeader(kind?.rawValue ?? "All interventions")
                    } footer: {
                        Text("\(results.count) of \(store.speeches.count) interventions · \(results.reduce(0) { $0 + $1.durationMinutes }) minutes on the floor.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 8)
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Speeches")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: "Words, topic or member")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Procedure", selection: $kind) {
                        Text("All procedures").tag(SpeechKind?.none)
                        ForEach(kindsPresent) { kind in
                            Text(kind.rawValue).tag(SpeechKind?.some(kind))
                        }
                    }
                } label: {
                    Label("Filter", systemImage: kind == nil
                          ? "line.3.horizontal.decrease.circle"
                          : "line.3.horizontal.decrease.circle.fill")
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SpeechListView()
            .parliamentDestinations()
    }
    .environment(ParliamentStore.preview)
}
