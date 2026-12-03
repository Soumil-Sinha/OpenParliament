//
//  CommitteeRow.swift
//  OpenParliament
//

import SwiftUI

/// A committee, with what kind it is and how many members in the dataset sit
/// on it.
struct CommitteeRow: View {
    let committee: Committee
    @Environment(ParliamentStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(committee.name)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                Text(committee.kind.shortTitle)
                Text("·")
                Text(memberLine)
                    .monospacedDigit()
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 3)
    }

    private var memberLine: String {
        let count = store.members(of: committee).count
        return count == 1 ? "1 member" : "\(count) members"
    }
}

#Preview {
    List {
        CommitteeRow(committee: Committee(name: "Standing Committee on Health & Family Welfare"))
        CommitteeRow(committee: Committee(name: "Public Accounts Committee"))
    }
    .listStyle(.plain)
    .environment(ParliamentStore.preview)
}
