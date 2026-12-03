//
//  SpeechDetailView.swift
//  OpenParliament
//

import SwiftUI

/// One intervention in full: who spoke, under which procedure, on what, and
/// what else was said in the same debate.
struct SpeechDetailView: View {
    let speech: Speech
    @Environment(ParliamentStore.self) private var store

    private var speaker: MP? { store.mp(id: speech.mpID) }
    private var bill: Bill? { speech.billID.flatMap { store.bill(id: $0) } }

    /// Other interventions in the same bill debate, or the speaker's other
    /// interventions when the speech isn't tied to a bill.
    private var related: [Speech] {
        let pool = speech.billID.map { store.interventions(onBill: $0) } ?? store.interventions(byMP: speech.mpID)
        return pool.filter { $0.id != speech.id }
    }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    MetaTag(text: speech.kind.rawValue)
                    Text(speech.headline)
                        .font(.title3)
                        .fontWeight(.semibold)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 6) {
                        Text(speech.date.formatted(date: .complete, time: .omitted))
                        Text("·")
                        Text("\(speech.durationMinutes) min")
                            .monospacedDigit()
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
                .listRowSeparator(.hidden)

                quote
                    .listRowSeparator(.hidden)
            }

            Section {
                if let speaker {
                    NavigationLink(value: speaker) {
                        MemberLine(mp: speaker, trailingNote: speaker.house.abbreviation)
                    }
                }
                if let bill {
                    NavigationLink(value: bill) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(bill.title)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(bill.referenceLine)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }
            } header: {
                SectionHeader(bill == nil ? "Speaker" : "Speaker and bill")
            } footer: {
                Text(speech.kind.explanation)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            }

            if !related.isEmpty {
                Section {
                    ForEach(related) { other in
                        NavigationLink(value: other) {
                            SpeechRow(
                                speech: other,
                                speakerName: speech.billID == nil ? nil : store.mp(id: other.mpID)?.name
                            )
                        }
                    }
                } header: {
                    SectionHeader(speech.billID == nil ? "Other interventions by this member" : "Elsewhere in this debate")
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(speech.kind == .billDebate ? "Speech" : speech.kind.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: shareText) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }
        }
    }

    private var quote: some View {
        HStack(alignment: .top, spacing: 12) {
            Rectangle()
                .fill(Theme.accent)
                .frame(width: 2)
            Text(speech.excerpt)
                .font(.body)
                .italic()
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Excerpt: \(speech.excerpt)")
    }

    private var shareText: String {
        let who = speaker.map { "\($0.name) (\($0.party.abbreviation), \($0.house.rawValue))" } ?? "A member"
        return "“\(speech.excerpt)”\n— \(who), \(speech.date.mediumDay)\n\n\(speech.topic)\nShared from OpenParliament (illustrative dataset)."
    }
}

#Preview("Bill debate") {
    NavigationStack {
        SpeechDetailView(speech: SampleData.speeches[0])
            .parliamentDestinations()
    }
    .environment(ParliamentStore.preview)
}

#Preview("Zero hour") {
    NavigationStack {
        SpeechDetailView(speech: SampleData.speeches.last!)
            .parliamentDestinations()
    }
    .environment(ParliamentStore.preview)
}
