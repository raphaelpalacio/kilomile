import SwiftUI
import Charts

/// 15 · Progress
struct ProgressTabView: View {
    enum Range: String, CaseIterable, Identifiable {
        case week = "Week", month = "Month", year = "Year"
        var id: String { rawValue }
    }

    @State private var range: Range = .week

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TabHeader(caption: "Your training", title: "Progress", subtitle: "Small steps, stronger weeks.")

                    HStack(spacing: 8) {
                        ForEach(Range.allCases) { option in
                            Button(option.rawValue) { range = option }
                                .kmText(.label, color: range == option ? .kmOnLime : .kmTextSecondary)
                                .padding(.horizontal, 20)
                                .frame(minHeight: 32)
                                .background(range == option ? Color.kmLime : Color.kmSurfaceRaised, in: .capsule)
                                .accessibilityAddTraits(range == option ? .isSelected : [])
                        }
                    }
                    .padding(.top, 24)

                    activityCard.padding(.top, 24)

                    Text("Your consistency").kmText(.heading).padding(.top, 28)
                    HStack(spacing: 14) {
                        metricCard("Run distance", value: sample.runKm, unit: "km \(sample.unitSuffix)")
                        metricCard("Lift sessions", value: sample.lifts, unit: sample.unitSuffix)
                    }
                    .padding(.top, 16)
                }
                .padding(.horizontal, KM.screenPadding)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .background(Color.kmBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Sample data (replace with HealthKit + logged sessions)

    private struct Sample {
        var workouts: Int
        var duration: String
        var bars: [(label: String, value: Double)]
        var highlight: Int?
        var runKm: String
        var lifts: String
        var unitSuffix: String
        var heading: String
    }

    private var sample: Sample {
        switch range {
        case .week:
            Sample(
                workouts: 3, duration: "2h 10m",
                bars: zip(["M", "T", "W", "T", "F", "S", "S"], [62.0, 96, 38, 79, 24, 53, 24]).map { ($0, $1) },
                highlight: TrainingStore.weekdayIndex(of: .now),
                runKm: "12.4", lifts: "2", unitSuffix: "this week", heading: "Training this week"
            )
        case .month:
            Sample(
                workouts: 12, duration: "8h 40m",
                bars: zip(["W1", "W2", "W3", "W4"], [70.0, 92, 58, 84]).map { ($0, $1) },
                highlight: 3,
                runKm: "48.2", lifts: "8", unitSuffix: "this month", heading: "Training this month"
            )
        case .year:
            Sample(
                workouts: 96, duration: "71h 05m",
                bars: zip(["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"],
                          [40.0, 55, 62, 70, 66, 80, 74, 60, 72, 88, 76, 30]).map { ($0, $1) },
                highlight: 11,
                runKm: "412", lifts: "64", unitSuffix: "this year", heading: "Training this year"
            )
        }
    }

    // MARK: Cards

    private var activityCard: some View {
        let data = sample
        return VStack(alignment: .leading, spacing: 0) {
            KMSectionLabel(data.heading)
            HStack(alignment: .firstTextBaseline) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(data.workouts)").kmText(.number).monospacedDigit()
                    Text("workouts").kmText(.body, color: .kmTextSecondary)
                }
                Spacer()
                Text(data.duration).kmText(.heading)
            }
            .padding(.top, 14)

            Chart(Array(data.bars.enumerated()), id: \.offset) { index, bar in
                BarMark(x: .value("Period", index), y: .value("Activity", bar.value), width: .fixed(20))
                    .cornerRadius(6)
                    .foregroundStyle(index == data.highlight ? Color.kmLime : Color.kmStroke)
            }
            .chartYAxis(.hidden)
            .chartXScale(domain: -0.5...(Double(data.bars.count) - 0.5))
            .chartXAxis {
                AxisMarks(values: Array(0..<data.bars.count)) { value in
                    AxisValueLabel {
                        if let index = value.as(Int.self), data.bars.indices.contains(index) {
                            Text(data.bars[index].label)
                                .font(.caption)
                                .foregroundStyle(Color.kmTextSecondary)
                        }
                    }
                }
            }
            .frame(height: 120)
            .padding(.top, 24)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
        .shadow(color: .black.opacity(0.22), radius: 8, y: 4)
    }

    private func metricCard(_ label: String, value: String, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            KMSectionLabel(label)
            Text(value).kmText(.number).monospacedDigit().padding(.top, 14)
            Text(unit).kmText(.caption, color: .kmTextSecondary).padding(.top, 10)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 110, alignment: .leading)
        .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
        .accessibilityElement(children: .combine)
    }
}

#Preview("Progress") {
    ProgressTabView().previewEnvironment()
}
