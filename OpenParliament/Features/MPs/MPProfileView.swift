//
//  MPProfileView.swift
//  OpenParliament
//

import SwiftUI

struct MPProfileView: View {
    let mp: MP
    @Environment(ParliamentStore.self) private var store

    private var interventions: [Speech] { store.interventions(byMP: mp.id) }

    /// One row per bill, carrying every role the member holds on it.
    private var engagedBills: [(bill: Bill, roles: [EngagementRole])] {
        let items = mp.engagedBillIDs.compactMap { id -> (bill: Bill, roles: [EngagementRole])? in
            guard let bill = store.bill(id: id) else { return nil }
            return (bill: bill, roles: mp.roles(onBill: id))
        }
        // Authorship first, then the most recently active bill.
        return items.sorted { lhs, rhs in
            let lhsRank = lhs.roles.first?.rank ?? Int.max
            let rhsRank = rhs.roles.first?.rank ?? Int.max
            if lhsRank != rhsRank { return lhsRank < rhsRank }
            return lhs.bill.lastActivity > rhs.bill.lastActivity
        }
    }

    var body: some View {
        List {
            Section {
                MPProfileHeader(mp: mp)
                    .listRowSeparator(.hidden)
                    .padding(.bottom, 4)
            }

            attendanceSection
            membershipSection
            billsSection
            speechesSection
        }
        .listStyle(.plain)
        .navigationTitle(mp.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                NavigationLink(value: Route.compare(firstID: mp.id, secondID: nil)) {
                    Label("Compare", systemImage: "rectangle.split.2x1")
                }
                .accessibilityIdentifier("profile.compare")
                ShareLink(item: mp.shareText) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }
        }
    }

    // MARK: - Sections

    private var attendanceSection: some View {
        Section {
            StatRow {
                StatTile(
                    value: mp.attendance.percentWhole,
                    label: "Attendance",
                    emphasized: true,
                    caption: "\(mp.attendanceHistory.count) sessions"
                )
                StatTile(
                    value: mp.attendanceTrend.signedPoints,
                    label: mp.firstSession.map { "Since \($0.session)" } ?? "Trend",
                    caption: mp.latestSession.map { "Latest \($0.session)" }
                )
                StatTile(
                    value: "\(mp.questionsAsked)",
                    label: "Questions asked",
                    caption: "Since \(mp.firstElected)"
                )
            }
            .padding(.vertical, 4)
            .listRowSeparator(.hidden)

            AttendanceChart(history: mp.attendanceHistory, average: mp.attendance)
                .listRowSeparator(.hidden)
        } header: {
            SectionHeader("Attendance by session")
        } footer: {
            Text("B Budget · M Monsoon · W Winter. Dashed line marks this member's average.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .padding(.bottom, 8)
        }
    }

    private var membershipSection: some View {
        Section {
            NavigationLink(value: mp.party) {
                KeyValueRow(label: mp.party.isParty ? "Party" : "Affiliation", value: mp.party.rawValue)
            }
            KeyValueRow(label: "House", value: mp.house.rawValue)
            KeyValueRow(label: "First elected", value: String(mp.firstElected))

            ForEach(mp.committees, id: \.self) { name in
                if let committee = store.committee(named: name) {
                    NavigationLink(value: committee) {
                        CommitteeRow(committee: committee)
                    }
                } else {
                    Text(name)
                        .font(.subheadline)
                }
            }
        } header: {
            SectionHeader("Party and committees")
        }
    }

    private var billsSection: some View {
        Section {
            if engagedBills.isEmpty {
                Text("Not on the record for any bill in this dataset.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 6)
            } else {
                ForEach(engagedBills, id: \.bill.id) { item in
                    NavigationLink(value: item.bill) {
                        BillEngagementRow(bill: item.bill, roles: item.roles)
                    }
                }
            }
        } header: {
            SectionHeader("Bills engaged with")
        }
    }

    private var speechesSection: some View {
        Section {
            if interventions.isEmpty {
                Text("No interventions on record.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 6)
            } else {
                ForEach(interventions) { speech in
                    NavigationLink(value: speech) {
                        SpeechRow(speech: speech, billTitle: speech.billID.flatMap { store.bill(id: $0)?.title })
                    }
                }
            }
        } header: {
            SectionHeader("Spoke on")
        } footer: {
            Text("\(interventions.count) interventions on record, \(interventions.reduce(0) { $0 + $1.durationMinutes }) minutes in all.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.vertical, 8)
        }
    }
}

#Preview {
    NavigationStack {
        MPProfileView(mp: SampleData.mps[0])
            .parliamentDestinations()
    }
    .environment(ParliamentStore.preview)
}
