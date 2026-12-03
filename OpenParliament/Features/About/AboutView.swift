//
//  AboutView.swift
//  OpenParliament
//

import SwiftUI

/// What the app is, how each figure is worked out, and what it stores.
struct AboutView: View {
    @Environment(ParliamentStore.self) private var store

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    Text("OpenParliament")
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text("Attendance registers, bill texts, budget documents and audit reports are public, but scattered across PDFs and portals. OpenParliament gathers them into one place where every record links to the related ones.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 6)
                .listRowSeparator(.hidden)

                AuditNote(finding: CAGFinding(
                    reference: "About this dataset",
                    note: "All \(store.mps.count) members, the parties, constituencies, \(store.bills.count) bills, \(store.schemes.count) schemes and every audit observation are illustrative. They do not describe any real person, party or report."
                ))
                .listRowSeparator(.hidden)
            }

            Section {
                method("Attendance", "The mean of a member's sitting attendance across every session they sat in. Members elected part-way through are averaged over fewer sessions, not penalised for the ones before.")
                method("Trend", "Attendance in the latest session minus attendance in the member's first recorded session, in percentage points.")
                method("Utilisation", "Actual expenditure as a share of the budget allocation, summed over the years shown. It can exceed 100 per cent when supplementary grants are voted.")
                method("Unspent", "Allocation minus actual expenditure over the same years.")
                method("Bill stage", "The furthest of four stages a bill has reached: introduced, examined by committee, passed by both Houses, or enacted on assent.")
                method("Followers", "Devices following a bill on the server. Each install has an anonymous identifier; no account or personal data is involved.")
            } header: {
                SectionHeader("How figures are worked out")
            }

            Section {
                method("What is stored", "On the server: which bills each anonymous device follows. On this device: the same list, follows made while offline, and the stage each followed bill was at when you last looked.")
                method("Alerts", "Stage alerts are posted by the app itself when it loads. No push service or third party is involved.")
            } header: {
                SectionHeader("Privacy")
            }

            Section {
                NavigationLink(value: Route.glossary) {
                    Label("Glossary of parliamentary terms", systemImage: "character.book.closed")
                }
            } footer: {
                Text("Built with SwiftUI, Swift Charts, Node.js and PostgreSQL.")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .padding(.vertical, 8)
            }
        }
        .listStyle(.plain)
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func method(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack {
        AboutView()
            .parliamentDestinations()
    }
    .environment(ParliamentStore.preview)
}
