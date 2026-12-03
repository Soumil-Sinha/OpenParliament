//
//  WelcomeView.swift
//  OpenParliament
//

import SwiftUI

/// Shown once, on first launch, over the loaded app.
struct WelcomeView: View {
    /// `@AppStorage` key recording that the welcome has been dismissed. Pass
    /// `-hasSeenWelcome YES` as a launch argument to skip it (UI tests do).
    static let seenKey = "hasSeenWelcome"

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 10) {
                        Image(systemName: "building.columns")
                            .font(.system(size: 40, weight: .light))
                            .foregroundStyle(Theme.accent)
                            .accessibilityHidden(true)
                        Text("Welcome to OpenParliament")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("Members, the bills they shape and the budgets those bills fund — linked together in one place.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 48)

                    feature("person.2", "Track members", "Attendance across every session, questions asked, committees and every speech on record.")
                    feature("doc.plaintext", "Follow legislation", "Where each bill stands, what it does in plain language, who sponsored it and who spoke on it.")
                    feature("chart.bar", "Audit the budget", "How much of each scheme's allocation was actually spent, and what the auditor found.")
                    feature("bell", "Know when bills move", "Follow a bill and the app tells you when it reaches a new stage — even if you followed it offline.")

                    Text("All names and figures in this dataset are illustrative.")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 24)
            }

            Button("Get started") { dismiss() }
                .buttonStyle(AccentButtonStyle())
                .padding(.horizontal, 28)
                .padding(.bottom, 20)
                .accessibilityIdentifier("welcome.start")
        }
        .interactiveDismissDisabled()
    }

    private func feature(_ systemImage: String, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(Theme.accent)
                .frame(width: 30)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    WelcomeView()
}
