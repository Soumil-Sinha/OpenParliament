//
//  BillEngagementRow.swift
//  OpenParliament
//

import SwiftUI

/// A bill a member is on the record for, with every capacity they acted in.
struct BillEngagementRow: View {
    let bill: Bill
    let roles: [EngagementRole]

    init(bill: Bill, roles: [EngagementRole]) {
        self.bill = bill
        self.roles = roles
    }

    init(bill: Bill, role: EngagementRole) {
        self.init(bill: bill, roles: [role])
    }

    private var isAuthor: Bool { roles.contains { $0.isAuthorship } }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(bill.title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                Text(roles.map(\.rawValue).joined(separator: " · "))
                    .font(.caption)
                    .fontWeight(isAuthor ? .medium : .regular)
                    .foregroundStyle(.secondary)
                Text("·")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                Text(bill.stage.title)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        BillEngagementRow(bill: SampleData.bills[2], role: .sponsor)
        BillEngagementRow(bill: SampleData.bills[1], roles: [.committeeMember, .debated])
    }
    .listStyle(.plain)
}
