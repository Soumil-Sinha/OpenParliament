//
//  PartyListView.swift
//  OpenParliament
//

import Charts
import SwiftUI

/// Members in the dataset by party, with each party's seats in both Houses.
struct PartyListView: View {
    @Environment(ParliamentStore.self) private var store

    var body: some View {
        List {
            Section {
                PartySeatsChart()
                    .listRowSeparator(.hidden)
            } header: {
                SectionHeader("Seats in this dataset")
            } footer: {
                Text("Darker segments are Lok Sabha seats, lighter ones Rajya Sabha.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 8)
            }

            Section {
                ForEach(store.parties) { party in
                    NavigationLink(value: party) {
                        PartyRow(party: party)
                    }
                }
            } header: {
                SectionHeader("Parties and independents")
            }
        }
        .listStyle(.plain)
        .navigationTitle("Parties")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// One party with its seat count and average attendance.
struct PartyRow: View {
    let party: Party
    @Environment(ParliamentStore.self) private var store

    var body: some View {
        let members = store.members(of: party)
        HStack(spacing: 12) {
            MetaTag(text: party.abbreviation)
                .frame(width: 52, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(party.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(members.count == 1 ? "1 member" : "\(members.count) members")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            AttendanceBadge(percent: store.averageAttendance(of: party))
        }
        .padding(.vertical, 4)
    }
}

/// Horizontal stacked bars: Lok Sabha and Rajya Sabha seats per party.
struct PartySeatsChart: View {
    @Environment(ParliamentStore.self) private var store

    private struct Seat: Identifiable {
        let party: String
        let house: House
        let count: Int
        var id: String { "\(party)-\(house.rawValue)" }
    }

    private var seats: [Seat] {
        store.parties.flatMap { party in
            House.allCases.map { house in
                Seat(
                    party: party.abbreviation,
                    house: house,
                    count: store.members(of: party).filter { $0.house == house }.count
                )
            }
        }
    }

    var body: some View {
        Chart(seats) { seat in
            BarMark(
                x: .value("Seats", seat.count),
                y: .value("Party", seat.party)
            )
            .foregroundStyle(by: .value("House", seat.house.rawValue))
            .cornerRadius(2)
        }
        .chartForegroundStyleScale([
            House.lokSabha.rawValue: Theme.accent,
            House.rajyaSabha.rawValue: Theme.accent.opacity(0.45)
        ])
        .chartXAxis {
            AxisMarks { _ in
                AxisGridLine().foregroundStyle(Theme.hairline)
                AxisValueLabel().font(.caption2).foregroundStyle(Color.secondary)
            }
        }
        .chartYAxis {
            AxisMarks { _ in
                AxisValueLabel().font(.caption).foregroundStyle(Color.secondary)
            }
        }
        .chartLegend(position: .bottom, alignment: .leading, spacing: 10)
        .frame(height: CGFloat(store.parties.count) * 30 + 50)
        .padding(.vertical, 8)
        .accessibilityLabel("Seats by party")
        .accessibilityValue(
            store.parties.map { "\($0.rawValue), \(store.members(of: $0).count) members" }.joined(separator: ". ")
        )
    }
}

#Preview {
    NavigationStack {
        PartyListView()
            .parliamentDestinations()
    }
    .environment(ParliamentStore.preview)
}
