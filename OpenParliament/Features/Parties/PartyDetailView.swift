//
//  PartyDetailView.swift
//  OpenParliament
//

import SwiftUI

/// A party's members in the dataset, how often they attend, and the bills
/// they put their names to.
struct PartyDetailView: View {
    let party: Party
    @Environment(ParliamentStore.self) private var store

    private var members: [MP] { store.members(of: party) }
    private var authored: [Bill] { store.billsAuthored(by: party) }
    private var speechCount: Int {
        let ids = Set(members.map(\.id))
        return store.speeches.filter { ids.contains($0.mpID) }.count
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    MetaTag(text: party.abbreviation)
                    Text(party.rawValue)
                        .font(.title3)
                        .fontWeight(.semibold)
                    if !party.isParty {
                        Text("Members elected without a party, grouped here for counting only.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.vertical, 4)
                .listRowSeparator(.hidden)

                StatRow {
                    StatTile(
                        value: store.averageAttendance(of: party).percentWhole,
                        label: "Attendance",
                        emphasized: true,
                        caption: "Members' average"
                    )
                    StatTile(
                        value: "\(members.reduce(0) { $0 + $1.questionsAsked })",
                        label: "Questions asked",
                        caption: "All members"
                    )
                    StatTile(
                        value: "\(speechCount)",
                        label: "Interventions",
                        caption: "On record"
                    )
                }
                .padding(.vertical, 4)
                .listRowSeparator(.hidden)
            }

            ForEach(House.allCases) { house in
                let inHouse = members.filter { $0.house == house }
                if !inHouse.isEmpty {
                    Section {
                        ForEach(inHouse) { mp in
                            NavigationLink(value: mp) {
                                MPRow(mp: mp)
                            }
                        }
                    } header: {
                        SectionHeader("\(house.rawValue) · \(inHouse.count)")
                    }
                }
            }

            Section {
                if authored.isEmpty {
                    Text("No bill in this dataset is sponsored by a member of this group.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 6)
                } else {
                    ForEach(authored) { bill in
                        NavigationLink(value: bill) {
                            BillRow(bill: bill)
                        }
                    }
                }
            } header: {
                SectionHeader("Bills sponsored or co-sponsored")
            }
        }
        .listStyle(.plain)
        .navigationTitle(party.abbreviation)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        PartyDetailView(party: .nationalProgressive)
            .parliamentDestinations()
    }
    .environment(ParliamentStore.preview)
}
