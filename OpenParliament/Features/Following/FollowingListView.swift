//
//  FollowingListView.swift
//  OpenParliament
//

import SwiftUI

/// Bills this device follows. Each follow is a row in the server's
/// `bill_follows` table, so the list survives reinstalls of the server and
/// is shared by every screen that shows a follow button. Offline follows are
/// kept on the device and sent when the server next answers.
struct FollowingListView: View {
    @Environment(ParliamentStore.self) private var store
    @State private var isShowingSettings = false

    var body: some View {
        NavigationStack {
            Group {
                if store.followedBills.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .navigationTitle("Following")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingSettings = true
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                    .accessibilityIdentifier("following.settings")
                }
            }
            .sheet(isPresented: $isShowingSettings) {
                SettingsView()
            }
            .parliamentDestinations()
        }
    }

    private var list: some View {
        List {
            updatesSection

            Section {
                ForEach(store.followedBills) { bill in
                    NavigationLink(value: bill) {
                        BillRow(bill: bill)
                    }
                    .swipeActions {
                        Button("Unfollow", systemImage: "bell.slash") {
                            Task { await store.setFollowing(false, bill: bill) }
                        }
                        .tint(Theme.chartNeutral)
                    }
                }
            } header: {
                SectionHeader("Bills you follow")
            } footer: {
                Text(syncNote)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 6)
                    .padding(.bottom, 12)
            }

            activitySection
        }
        .listStyle(.plain)
        .refreshable { await store.load() }
    }

    @ViewBuilder
    private var updatesSection: some View {
        if !store.stageUpdates.isEmpty {
            Section {
                ForEach(store.stageUpdates) { update in
                    if let bill = store.bill(id: update.billID) {
                        NavigationLink(value: bill) {
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: "arrow.forward.circle.fill")
                                    .foregroundStyle(Theme.accent)
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(update.billTitle)
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .fixedSize(horizontal: false, vertical: true)
                                    Text(update.summary)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                Button("Mark as seen", action: store.acknowledgeStageUpdates)
                    .font(.subheadline)
                    .foregroundStyle(Theme.accent)
            } header: {
                SectionHeader("Stage changes")
            }
        }
    }

    @ViewBuilder
    private var activitySection: some View {
        let items = Array(store.followedActivity.prefix(8))
        if !items.isEmpty {
            Section {
                ForEach(items) { item in
                    switch item {
                    case .stage(let activity):
                        NavigationLink(value: activity.bill) {
                            ActivityRow(activity: activity)
                        }
                    case .speech(let speech):
                        NavigationLink(value: speech) {
                            SpeechRow(
                                speech: speech,
                                speakerName: store.mp(id: speech.mpID)?.name,
                                billTitle: speech.billID.flatMap { store.bill(id: $0)?.title }
                            )
                        }
                    }
                }
            } header: {
                SectionHeader("Recent on these bills")
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No bills followed", systemImage: "bell")
        } description: {
            Text("Open any bill and tap Follow this bill to keep track of it here. You'll see when it moves to a new stage.")
        }
    }

    private var syncNote: String {
        switch store.source {
        case .server:
            if let synced = store.lastSynced {
                "Saved to the OpenParliament server · synced \(synced.formatted(date: .omitted, time: .shortened))."
            } else {
                "Saved to the OpenParliament server."
            }
        case .bundled:
            store.pendingFollowCount == 0
                ? "Offline · follows are kept on this device until the server is reachable."
                : "Offline · \(store.pendingFollowCount) change\(store.pendingFollowCount == 1 ? "" : "s") will be sent when the server is reachable."
        }
    }
}

#Preview {
    FollowingListView()
        .environment(ParliamentStore.preview)
}
