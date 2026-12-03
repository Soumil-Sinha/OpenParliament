//
//  OverviewView.swift
//  OpenParliament
//
//  The first tab: Parliament at a glance, what moved most recently, where
//  the budget stands, and the way into everything that isn't a tab of its
//  own — parties, committees, speeches, the comparison tool and the glossary.
//  Its search field searches the whole dataset.
//

import SwiftUI

struct OverviewView: View {
    @Environment(ParliamentStore.self) private var store
    @State private var query = ""
    @State private var isShowingSettings = false

    private var isSearching: Bool {
        !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Group {
                if isSearching {
                    SearchResultsView(query: query)
                } else {
                    dashboard
                }
            }
            .navigationTitle("Overview")
            .searchable(text: $query, prompt: "Search members, bills, schemes, speeches")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingSettings = true
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                    .accessibilityIdentifier("overview.settings")
                }
            }
            .sheet(isPresented: $isShowingSettings) {
                SettingsView()
            }
            .parliamentDestinations()
        }
    }

    // MARK: - Dashboard

    private var dashboard: some View {
        List {
            glanceSection
            stagesSection
            activitySection
            budgetSection
            browseSection
        }
        .listStyle(.plain)
        .refreshable { await store.load() }
        .accessibilityIdentifier("overview.list")
    }

    private var glanceSection: some View {
        Section {
            StatRow {
                StatTile(
                    value: "\(store.mps.count)",
                    label: "Members",
                    caption: "\(store.mps.filter { $0.house == .lokSabha }.count) LS · \(store.mps.filter { $0.house == .rajyaSabha }.count) RS"
                )
                StatTile(
                    value: "\(store.bills.filter { $0.stage.isPending }.count)",
                    label: "Bills pending",
                    caption: "of \(store.bills.count) tracked"
                )
                StatTile(
                    value: store.averageAttendance.percentWhole,
                    label: "Attendance",
                    emphasized: true,
                    caption: "Average, \(store.sessionsCovered) sessions"
                )
            }
            .padding(.vertical, 4)
            .listRowSeparator(.hidden)
        } header: {
            SectionHeader("Parliament at a glance")
        }
    }

    private var stagesSection: some View {
        Section {
            StageBreakdownChart()
                .listRowSeparator(.hidden)
        } header: {
            SectionHeader("Where the bills stand")
        }
    }

    private var activitySection: some View {
        Section {
            ForEach(store.stageActivity.prefix(4)) { item in
                NavigationLink(value: item.bill) {
                    ActivityRow(activity: item)
                }
            }
            NavigationLink(value: Route.activity) {
                Text("All legislative activity")
                    .font(.subheadline)
                    .foregroundStyle(Theme.accent)
            }
            .accessibilityIdentifier("overview.allActivity")
        } header: {
            SectionHeader("Latest activity")
        }
    }

    private var budgetSection: some View {
        Section {
            StatRow {
                StatTile(value: store.totalAllocation.croreFormatted, label: "Allocated", caption: "\(store.schemes.count) schemes")
                StatTile(value: store.totalActual.croreFormatted, label: "Spent", emphasized: true,
                         caption: "\(store.overallUtilisation.percentWhole) utilised")
            }
            .padding(.vertical, 4)
            .listRowSeparator(.hidden)

            ForEach(lowestUtilisation) { scheme in
                NavigationLink(value: scheme) {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(scheme.name)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(scheme.sector)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 8)
                        UtilisationBar(fraction: scheme.utilisation / 100)
                        Text(scheme.utilisation.percentWhole)
                            .font(.caption)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 3)
                }
            }
        } header: {
            SectionHeader("Budget · least utilised")
        } footer: {
            Text("\(store.budgetPeriodLine). Utilisation is actual spend as a share of allocation.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .padding(.bottom, 8)
        }
    }

    private var lowestUtilisation: [BudgetScheme] {
        Array(store.schemes.sorted { $0.utilisation < $1.utilisation }.prefix(3))
    }

    private var browseSection: some View {
        Section {
            browseLink("Parties", detail: "\(store.parties.count) groups", systemImage: "person.3", route: .parties)
            browseLink("Committees", detail: "\(store.committees.count) committees", systemImage: "person.crop.rectangle.stack", route: .committees)
            browseLink("Speeches", detail: "\(store.speeches.count) interventions", systemImage: "text.quote", route: .speeches)
            browseLink("Compare members", detail: "Side by side", systemImage: "rectangle.split.2x1", route: .compare(firstID: nil, secondID: nil))
            browseLink("Glossary", detail: "Terms explained", systemImage: "character.book.closed", route: .glossary)
        } header: {
            SectionHeader("Browse")
        } footer: {
            Text("All members, parties, bills and figures are illustrative.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .padding(.top, 6)
                .padding(.bottom, 16)
        }
    }

    private func browseLink(_ title: String, detail: String, systemImage: String, route: Route) -> some View {
        NavigationLink(value: route) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.body)
                    .foregroundStyle(Theme.accent)
                    .frame(width: 26)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer(minLength: 8)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 4)
        }
        .accessibilityIdentifier("browse.\(title)")
    }
}

#Preview {
    OverviewView()
        .environment(ParliamentStore.preview)
}
