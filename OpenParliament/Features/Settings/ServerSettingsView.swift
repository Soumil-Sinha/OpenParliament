//
//  ServerSettingsView.swift
//  OpenParliament
//

import SwiftUI

/// Where the app's data comes from. Lets the user point the app at a server
/// on another machine (needed on a physical device), check that it answers,
/// and reconnect. Pushed from Settings.
struct ServerSettingsView: View {
    @Environment(ParliamentStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var address = ""
    @State private var check: CheckState = .idle
    @State private var isConnecting = false

    private enum CheckState: Equatable {
        case idle
        case checking
        case reachable
        case unreachable(String)
    }

    private var parsedURL: URL? { APIConfiguration.parse(address) }

    var body: some View {
        Form {
            Section {
                TextField("http://localhost:8080", text: $address)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .onChange(of: address) { check = .idle }
                    .accessibilityIdentifier("server.address")
            } header: {
                Text("Server address")
            } footer: {
                Text("The simulator reaches a server on this Mac at localhost. On an iPhone, use the Mac’s address on the same Wi-Fi network.")
            }

            Section {
                Button {
                    Task { await runCheck() }
                } label: {
                    HStack {
                        Text("Test connection")
                        Spacer()
                        checkIndicator
                    }
                }
                .disabled(parsedURL == nil || check == .checking)

                Button("Restore default") {
                    address = APIConfiguration.defaultBaseURL.absoluteString
                }
            }

            Section {
                Button {
                    guard let url = parsedURL else { return }
                    isConnecting = true
                    Task {
                        await store.connect(to: url)
                        isConnecting = false
                        dismiss()
                    }
                } label: {
                    HStack {
                        Text("Connect and reload")
                        Spacer()
                        if isConnecting { ProgressView() }
                    }
                }
                .disabled(parsedURL == nil || isConnecting)

                if store.source == .bundled {
                    Button("Keep using offline data") { dismiss() }
                }
            } footer: {
                Text(store.source == .server
                     ? "Connected to \(store.serverURL.absoluteString)."
                     : "Offline. Connecting sends any follows made offline to the server.")
            }

            Section {
                KeyValueRow(label: "Source", value: store.source == .server ? "Server" : "Bundled sample")
                if let synced = store.lastSynced {
                    KeyValueRow(label: "Last synced", value: synced.formatted(date: .abbreviated, time: .shortened))
                }
            } header: {
                Text("Current data")
            }
        }
        .navigationTitle("Server")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { address = store.serverURL.absoluteString }
    }

    @ViewBuilder
    private var checkIndicator: some View {
        switch check {
        case .idle:
            EmptyView()
        case .checking:
            ProgressView()
        case .reachable:
            Label("Connected", systemImage: "checkmark.circle")
                .labelStyle(.titleAndIcon)
                .font(.footnote)
                .foregroundStyle(Theme.accent)
        case .unreachable(let message):
            Text(message)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
        }
    }

    private func runCheck() async {
        guard let url = parsedURL else { return }
        check = .checking
        do {
            let health = try await store.checkConnection(to: url)
            check = health.database == "connected" ? .reachable : .unreachable("Database offline")
        } catch {
            check = .unreachable("No response")
        }
    }
}

#Preview {
    NavigationStack {
        ServerSettingsView()
    }
    .environment(ParliamentStore.preview)
}
