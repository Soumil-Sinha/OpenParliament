//
//  SpeechRow.swift
//  OpenParliament
//

import SwiftUI

/// One intervention: topic, a line of what was said, and when. Pass
/// `speakerName` where the member isn't obvious from the screen (a bill's
/// debate, search results) and `billTitle` where the bill isn't.
struct SpeechRow: View {
    let speech: Speech
    var speakerName: String? = nil
    var billTitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(speech.headline)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)

            Text(speech.excerpt)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                if let speakerName {
                    Text(speakerName)
                        .fontWeight(.medium)
                    Text("·")
                }
                Text(speech.date.mediumDay)
                    .monospacedDigit()
                Text("·")
                Text("\(speech.durationMinutes) min")
                    .monospacedDigit()
                Text("·")
                Text(billTitle == nil ? speech.kind.rawValue : "On a bill")
            }
            .font(.caption2)
            .foregroundStyle(.tertiary)
            .lineLimit(1)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        SpeechRow(speech: SampleData.speeches[0], billTitle: SampleData.bills[2].title)
        SpeechRow(speech: SampleData.speeches[2], speakerName: "Ananya Raghavan")
        SpeechRow(speech: SampleData.speeches.last!)
    }
    .listStyle(.plain)
}
