//
//  CommitteeDetailView.swift
//  OpenParliament
//

import SwiftUI

/// A committee: what it does, who sits on it and which bills it examined.
struct CommitteeDetailView: View {
    let committee: Committee
    @Environment(ParliamentStore.self) private var store

    private var members: [MP] { store.members(of: committee) }
    private var referredBills: [Bill] { store.billsReferred(to: committee) }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(committee.kind.rawValue.uppercased())
                        .font(.caption)
                        .fontWeight(.medium)
                        .tracking(0.7)
                        .foregroundStyle(.secondary)
                    Text(committee.name)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(committee.kind.explanation)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2)
                }
                .padding(.vertical, 4)
                .listRowSeparator(.hidden)

                StatRow {
                    StatTile(value: "\(members.count)", label: "Members", emphasized: true, caption: "In this dataset")
                    StatTile(value: "\(members.filter { $0.house == .lokSabha }.count)", label: "Lok Sabha")
                    StatTile(value: "\(members.filter { $0.house == .rajyaSabha }.count)", label: "Rajya Sabha")
                }
                .padding(.vertical, 4)
                .listRowSeparator(.hidden)
            }

            Section {
                ForEach(members) { mp in
                    NavigationLink(value: mp) {
                        MemberLine(mp: mp, trailingNote: mp.house.abbreviation)
                    }
                }
            } header: {
                SectionHeader("Members")
            }

            Section {
                if referredBills.isEmpty {
                    Text("No bill in this dataset was referred to this committee.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 6)
                } else {
                    ForEach(referredBills) { bill in
                        NavigationLink(value: bill) {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(bill.title)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .fixedSize(horizontal: false, vertical: true)
                                if let referral = bill.committeeReferral {
                                    Text("Referred \(referral.date.mediumDay) · now \(bill.stage.title)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            } header: {
                SectionHeader("Bills examined")
            }
        }
        .listStyle(.plain)
        .navigationTitle(committee.shortName)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        CommitteeDetailView(committee: Committee(name: "Standing Committee on Water Resources"))
            .parliamentDestinations()
    }
    .environment(ParliamentStore.preview)
}
