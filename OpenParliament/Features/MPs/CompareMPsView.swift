//
//  CompareMPsView.swift
//  OpenParliament
//

import Charts
import SwiftUI

/// Two members side by side: attendance over the same sessions, and the
/// figures from their profiles in one table.
struct CompareMPsView: View {
    @Environment(ParliamentStore.self) private var store
    @State private var firstID: String?
    @State private var secondID: String?

    init(firstID: String? = nil, secondID: String? = nil) {
        _firstID = State(initialValue: firstID)
        _secondID = State(initialValue: secondID)
    }

    private var first: MP? { firstID.flatMap { store.mp(id: $0) } }
    private var second: MP? { secondID.flatMap { store.mp(id: $0) } }

    var body: some View {
        List {
            Section {
                picker(title: "First member", selection: $firstID, excluding: secondID)
                    .accessibilityIdentifier("compare.first")
                picker(title: "Second member", selection: $secondID, excluding: firstID)
                    .accessibilityIdentifier("compare.second")
            } header: {
                SectionHeader("Members")
            }

            if let first, let second {
                Section {
                    CompareAttendanceChart(first: first, second: second)
                        .listRowSeparator(.hidden)
                } header: {
                    SectionHeader("Attendance by session")
                } footer: {
                    Text("Sessions a member did not sit in are left blank.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 8)
                }

                Section {
                    CompareTableHeader(first: first, second: second)
                    ForEach(metrics(first, second), id: \.label) { metric in
                        CompareRow(metric: metric)
                    }
                } header: {
                    SectionHeader("On the record")
                }
            } else {
                Section {
                    Text("Choose two members to compare their attendance, questions, bills and speeches.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 6)
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Compare")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func picker(title: String, selection: Binding<String?>, excluding: String?) -> some View {
        Picker(title, selection: selection) {
            Text("Choose…").tag(String?.none)
            ForEach(store.mps.sorted { $0.name < $1.name }.filter { $0.id != excluding }) { mp in
                Text("\(mp.name) (\(mp.party.abbreviation))").tag(String?.some(mp.id))
            }
        }
        .pickerStyle(.navigationLink)
        .font(.subheadline)
    }

    private func metrics(_ a: MP, _ b: MP) -> [CompareMetric] {
        let speechesA = store.interventions(byMP: a.id)
        let speechesB = store.interventions(byMP: b.id)
        return [
            CompareMetric(label: "Party", first: a.party.abbreviation, second: b.party.abbreviation),
            CompareMetric(label: "House", first: a.house.abbreviation, second: b.house.abbreviation),
            CompareMetric(label: "First elected", first: String(a.firstElected), second: String(b.firstElected)),
            CompareMetric(label: "Attendance", first: a.attendance.percentWhole, second: b.attendance.percentWhole,
                          leader: leader(a.attendance, b.attendance)),
            CompareMetric(label: "Trend", first: a.attendanceTrend.signedPoints, second: b.attendanceTrend.signedPoints),
            CompareMetric(label: "Questions asked", first: "\(a.questionsAsked)", second: "\(b.questionsAsked)",
                          leader: leader(Double(a.questionsAsked), Double(b.questionsAsked))),
            CompareMetric(label: "Bills authored", first: "\(a.authoredBillIDs.count)", second: "\(b.authoredBillIDs.count)",
                          leader: leader(Double(a.authoredBillIDs.count), Double(b.authoredBillIDs.count))),
            CompareMetric(label: "Bills engaged", first: "\(a.engagedBillIDs.count)", second: "\(b.engagedBillIDs.count)",
                          leader: leader(Double(a.engagedBillIDs.count), Double(b.engagedBillIDs.count))),
            CompareMetric(label: "Interventions", first: "\(speechesA.count)", second: "\(speechesB.count)",
                          leader: leader(Double(speechesA.count), Double(speechesB.count))),
            CompareMetric(label: "Minutes spoken",
                          first: "\(speechesA.reduce(0) { $0 + $1.durationMinutes })",
                          second: "\(speechesB.reduce(0) { $0 + $1.durationMinutes })"),
            CompareMetric(label: "Committees", first: "\(a.committees.count)", second: "\(b.committees.count)")
        ]
    }

    private func leader(_ a: Double, _ b: Double) -> CompareMetric.Leader {
        if abs(a - b) < 0.5 { return .tie }
        return a > b ? .first : .second
    }
}

// MARK: - Pieces

struct CompareMetric {
    enum Leader { case first, second, tie, none }

    let label: String
    let first: String
    let second: String
    var leader: Leader = .none
}

private struct CompareTableHeader: View {
    let first: MP
    let second: MP

    var body: some View {
        HStack {
            Text("")
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(first.name.split(separator: " ").last.map(String.init) ?? first.name)
                .frame(width: 96, alignment: .trailing)
            Text(second.name.split(separator: " ").last.map(String.init) ?? second.name)
                .frame(width: 96, alignment: .trailing)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.secondary)
        .lineLimit(1)
    }
}

private struct CompareRow: View {
    let metric: CompareMetric

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(metric.label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            value(metric.first, leads: metric.leader == .first)
            value(metric.second, leads: metric.leader == .second)
        }
        .accessibilityElement(children: .combine)
    }

    private func value(_ text: String, leads: Bool) -> some View {
        Text(text)
            .font(.subheadline)
            .fontWeight(leads ? .semibold : .regular)
            .monospacedDigit()
            .foregroundStyle(leads ? Theme.accent : Color.primary)
            .frame(width: 96, alignment: .trailing)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }
}

/// Two attendance lines on the session axis — accent for the first member,
/// gray for the second.
struct CompareAttendanceChart: View {
    let first: MP
    let second: MP

    private struct Point: Identifiable {
        let member: String
        let session: String
        let value: Double
        var id: String { "\(member)-\(session)" }
    }

    private var sessions: [String] {
        Fixture.sessionLabels.map(\.short).filter { label in
            (first.attendanceHistory + second.attendanceHistory).contains { $0.shortLabel == label }
        }
    }

    private var points: [Point] {
        [first, second].flatMap { mp in
            mp.attendanceHistory.map { Point(member: mp.name, session: $0.shortLabel, value: $0.attendance) }
        }
    }

    var body: some View {
        Chart(points) { point in
            LineMark(
                x: .value("Session", point.session),
                y: .value("Attendance", point.value)
            )
            .foregroundStyle(by: .value("Member", point.member))
            .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            .interpolationMethod(.monotone)

            PointMark(
                x: .value("Session", point.session),
                y: .value("Attendance", point.value)
            )
            .foregroundStyle(by: .value("Member", point.member))
            .symbolSize(20)
        }
        .chartForegroundStyleScale([
            first.name: Theme.accent,
            second.name: Theme.chartNeutral
        ])
        .chartXScale(domain: sessions)
        .chartYScale(domain: 40...100)
        .chartYAxis {
            AxisMarks(position: .leading, values: [40.0, 60, 80, 100]) { value in
                AxisGridLine().foregroundStyle(Theme.hairline)
                AxisValueLabel {
                    if let percent = value.as(Double.self) {
                        Text("\(Int(percent))")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .font(.caption2)
                    .foregroundStyle(Color.secondary)
            }
        }
        .chartLegend(position: .bottom, alignment: .leading, spacing: 10)
        .frame(height: 190)
        .padding(.vertical, 8)
        .accessibilityLabel("Attendance by session for \(first.name) and \(second.name)")
    }
}

#Preview {
    NavigationStack {
        CompareMPsView(firstID: "mp-raghavan", secondID: "mp-siddiqui")
            .parliamentDestinations()
    }
    .environment(ParliamentStore.preview)
}
