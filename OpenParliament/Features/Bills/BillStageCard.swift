//
//  BillStageCard.swift
//  OpenParliament
//

import SwiftUI

/// Stepper, status sentence and the screen's one primary action.
struct BillStageCard: View {
    let stage: BillStage
    @Binding var isFollowing: Bool
    /// Followers across all devices, or nil when the server hasn't said.
    var followers: Int? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            StageStepper(current: stage)
                .padding(.top, 6)

            Text(stage.statusLine)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                isFollowing.toggle()
            } label: {
                Label(
                    isFollowing ? "Following this bill" : "Follow this bill",
                    systemImage: isFollowing ? "checkmark" : "bell"
                )
            }
            .buttonStyle(AccentButtonStyle(prominent: !isFollowing))
            .accessibilityIdentifier("bill.follow")

            if let followers {
                Text(followerLine(followers))
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.bottom, 4)
    }

    private func followerLine(_ count: Int) -> String {
        switch count {
        case 0: "No one follows this bill yet."
        case 1: "1 device follows this bill."
        default: "\(count) devices follow this bill."
        }
    }
}

private struct BillStageCardPreview: View {
    @State private var isFollowing = false

    var body: some View {
        BillStageCard(stage: .committee, isFollowing: $isFollowing, followers: 12)
            .padding()
    }
}

#Preview {
    BillStageCardPreview()
}
