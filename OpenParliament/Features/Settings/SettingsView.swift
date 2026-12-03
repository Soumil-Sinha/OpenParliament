//
//  SettingsView.swift
//  OpenParliament
//

import SwiftUI

/// Where the data comes from, stage alerts, appearance, and the reference
/// pages. Presented as a sheet from Overview and Following.
struct SettingsView: View {
    @Environment(ParliamentStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @AppStorage(StageAlerts.enabledKey) private var alertsEnabled = false
    @AppStorage(Appearance.storageKey) private var appearance: Appearance = .system
    @AppStorage(WelcomeView.seenKey) private var hasSeenWelcome = true

    @State private var alertsDenied = false
    @State private var simulationNote: String?

    var body: some View {
        NavigationStack {
            Form {
                dataSection
                alertsSection
                appearanceSection
                aboutSection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .about: AboutView()
                case .glossary: GlossaryView()
                default: EmptyView()
                }
            }
        }
    }

    // MARK: - Sections

    private var dataSection: some View {
        Section {
            NavigationLink {
                ServerSettingsView()
            } label: {
                HStack {
                    Label("Server", systemImage: "server.rack")
                    Spacer()
                    Text(store.source == .server ? (store.serverURL.host() ?? "Connected") : "Offline")
                        .foregroundStyle(.secondary)
                }
            }
            .accessibilityIdentifier("settings.server")

            KeyValueRow(label: "Members", value: "\(store.mps.count)")
            KeyValueRow(label: "Bills", value: "\(store.bills.count)")
            KeyValueRow(label: "Schemes", value: "\(store.schemes.count)")
            KeyValueRow(label: "Speeches", value: "\(store.speeches.count)")
            if store.pendingFollowCount > 0 {
                KeyValueRow(label: "Follows waiting to sync", value: "\(store.pendingFollowCount)")
            }
        } header: {
            Text("Data")
        } footer: {
            Text(store.source == .server
                 ? "Records are loaded from the OpenParliament server's PostgreSQL database."
                 : "Showing the records bundled with the app. Follows are kept on this device and sent when the server is reachable.")
        }
    }

    private var alertsSection: some View {
        Section {
            Toggle("Stage change alerts", isOn: Binding(
                get: { alertsEnabled },
                set: { newValue in
                    if newValue {
                        Task {
                            let allowed = await StageAlerts.requestAuthorization()
                            alertsEnabled = allowed
                            alertsDenied = !allowed
                        }
                    } else {
                        alertsEnabled = false
                    }
                }
            ))
            .accessibilityIdentifier("settings.alerts")

            Button("Preview a stage alert") {
                simulationNote = store.simulateStageChange()
                    ? "Done — see the Following tab\(alertsEnabled ? " and the alert banner" : "")."
                    : "Follow a bill that has passed its first stage, then try again."
            }
            .disabled(store.followedBills.isEmpty)

            if let simulationNote {
                Text(simulationNote)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Alerts")
        } footer: {
            Text(alertsDenied
                 ? "Notifications are turned off for OpenParliament in the Settings app."
                 : "When a bill you follow moves to a new stage, the app tells you the next time it loads. The preview replays the most recent stage of a followed bill as if it had just happened.")
        }
    }

    private var appearanceSection: some View {
        Section {
            Picker("Appearance", selection: $appearance) {
                ForEach(Appearance.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
        } header: {
            Text("Display")
        }
    }

    private var aboutSection: some View {
        Section {
            NavigationLink(value: Route.about) {
                Label("About OpenParliament", systemImage: "info.circle")
            }
            NavigationLink(value: Route.glossary) {
                Label("Glossary", systemImage: "character.book.closed")
            }
            Button {
                hasSeenWelcome = false
                dismiss()
            } label: {
                Label("Show welcome again", systemImage: "hand.wave")
            }
        } header: {
            Text("About")
        } footer: {
            Text("Version \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0") · All members, parties and figures are illustrative.")
        }
    }
}

#Preview {
    SettingsView()
        .environment(ParliamentStore.preview)
}
