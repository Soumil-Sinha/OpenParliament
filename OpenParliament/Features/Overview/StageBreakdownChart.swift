//
//  StageBreakdownChart.swift
//  OpenParliament
//

import Charts
import SwiftUI

/// Bills at each of the four stages, as a single row of horizontal bars.
struct StageBreakdownChart: View {
    @Environment(ParliamentStore.self) private var store

    private struct Count: Identifiable {
        let stage: BillStage
        let bills: Int
        var id: Int { stage.rawValue }
    }

    private var counts: [Count] {
        BillStage.allCases.map { Count(stage: $0, bills: store.billCount(at: $0)) }
    }

    var body: some View {
        Chart(counts) { count in
            BarMark(
                x: .value("Bills", count.bills),
                y: .value("Stage", count.stage.title)
            )
            .foregroundStyle(Theme.accent)
            .cornerRadius(2)
            .annotation(position: .trailing, alignment: .leading, spacing: 6) {
                Text("\(count.bills)")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
        .chartYScale(domain: BillStage.allCases.map(\.title))
        .chartXAxis(.hidden)
        .chartYAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
            }
        }
        .frame(height: 140)
        .padding(.vertical, 6)
        .accessibilityLabel("Bills by stage")
        .accessibilityValue(counts.map { "\($0.stage.title), \($0.bills)" }.joined(separator: ". "))
    }
}

#Preview {
    StageBreakdownChart()
        .padding()
        .environment(ParliamentStore.preview)
}
