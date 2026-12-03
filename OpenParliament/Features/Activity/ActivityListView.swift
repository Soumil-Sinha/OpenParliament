//
//  ActivityListView.swift
//  OpenParliament
//

import SwiftUI

/// Every dated step in every bill's passage, newest first, grouped by year.
struct ActivityListView: View {
    @Environment(ParliamentStore.self) private var store
    @State private var stage: BillStage?

    private var items: [BillActivity] {
        store.stageActivity.filter { stage == nil || $0.event.stage == stage }
    }

    private var years: [Int] {
        let calendar = Calendar(identifier: .gregorian)
        return Array(Set(items.map { calendar.component(.year, from: $0.event.date) })).sorted(by: >)
    }

    var body: some View {
        List {
            ForEach(years, id: \.self) { year in
                Section {
                    ForEach(items.filter { Calendar(identifier: .gregorian).component(.year, from: $0.event.date) == year }) { item in
                        NavigationLink(value: item.bill) {
                            ActivityRow(activity: item)
                        }
                    }
                } header: {
                    SectionHeader(String(year))
                }
            }
        }
        .listStyle(.plain)
        .overlay {
            if items.isEmpty {
                ContentUnavailableView("No activity", systemImage: "calendar", description: Text("No bill reached this stage in the dataset."))
            }
        }
        .navigationTitle("Legislative activity")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Stage", selection: $stage) {
                        Text("Every stage").tag(BillStage?.none)
                        ForEach(BillStage.allCases) { stage in
                            Text(stage.title).tag(BillStage?.some(stage))
                        }
                    }
                } label: {
                    Label("Filter", systemImage: stage == nil
                          ? "line.3.horizontal.decrease.circle"
                          : "line.3.horizontal.decrease.circle.fill")
                }
            }
        }
    }
}

/// One step in a bill's passage, for activity feeds.
struct ActivityRow: View {
    let activity: BillActivity

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 8) {
                StageChip(stage: activity.event.stage)
                Spacer(minLength: 8)
                Text(activity.event.date.mediumDay)
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Text(activity.bill.title)
                .font(.subheadline)
                .fontWeight(.medium)
                .fixedSize(horizontal: false, vertical: true)
            Text(activity.event.detail)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        ActivityListView()
            .parliamentDestinations()
    }
    .environment(ParliamentStore.preview)
}
