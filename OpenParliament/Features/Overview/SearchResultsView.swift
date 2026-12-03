//
//  SearchResultsView.swift
//  OpenParliament
//

import SwiftUI

/// Results for a search across the whole dataset, grouped by kind. Every
/// word of the query must match somewhere in a record for it to appear.
struct SearchResultsView: View {
    let query: String
    @Environment(ParliamentStore.self) private var store

    /// Results beyond this many per kind are reached through "Show all".
    private let limit = 5

    var body: some View {
        let results = store.search(query)
        if results.isEmpty {
            ContentUnavailableView.search(text: query)
        } else {
            List {
                if !results.mps.isEmpty {
                    Section {
                        ForEach(results.mps.prefix(limit)) { mp in
                            NavigationLink(value: mp) { MPRow(mp: mp) }
                        }
                    } header: {
                        header("Members", count: results.mps.count)
                    }
                }

                if !results.bills.isEmpty {
                    Section {
                        ForEach(results.bills.prefix(limit)) { bill in
                            NavigationLink(value: bill) { BillRow(bill: bill) }
                        }
                    } header: {
                        header("Bills", count: results.bills.count)
                    }
                }

                if !results.schemes.isEmpty {
                    Section {
                        ForEach(results.schemes.prefix(limit)) { scheme in
                            NavigationLink(value: scheme) { SchemeRow(scheme: scheme) }
                        }
                    } header: {
                        header("Budget schemes", count: results.schemes.count)
                    }
                }

                if !results.speeches.isEmpty {
                    Section {
                        ForEach(results.speeches.prefix(limit)) { speech in
                            NavigationLink(value: speech) {
                                SpeechRow(
                                    speech: speech,
                                    speakerName: store.mp(id: speech.mpID)?.name,
                                    billTitle: speech.billID.flatMap { store.bill(id: $0)?.title }
                                )
                            }
                        }
                        if results.speeches.count > limit {
                            NavigationLink(value: Route.speeches) {
                                Text("Search all \(store.speeches.count) speeches")
                                    .font(.subheadline)
                                    .foregroundStyle(Theme.accent)
                            }
                        }
                    } header: {
                        header("Speeches", count: results.speeches.count)
                    }
                }

                if !results.committees.isEmpty {
                    Section {
                        ForEach(results.committees.prefix(limit)) { committee in
                            NavigationLink(value: committee) { CommitteeRow(committee: committee) }
                        }
                    } header: {
                        header("Committees", count: results.committees.count)
                    }
                }
            }
            .listStyle(.plain)
            .accessibilityIdentifier("search.results")
        }
    }

    private func header(_ title: String, count: Int) -> some View {
        SectionHeader(count > limit ? "\(title) · \(limit) of \(count)" : "\(title) · \(count)")
    }
}

#Preview {
    NavigationStack {
        SearchResultsView(query: "water")
            .parliamentDestinations()
    }
    .environment(ParliamentStore.preview)
}
