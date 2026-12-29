import SwiftUI

/// 12 · Run tracking
struct RunTrackingView: View {
    let onFinish: () -> Void

    // Placeholder pace until CoreLocation / HealthKit tracking is wired up.
    private let paceSecondsPerKm = 353 // 5:53 / km

    @State private var accumulated: TimeInterval = 0
    @State private var resumedAt: Date? = .now

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Easy run").kmText(.display)
                Text("OUTDOOR RUN  ·  \(resumedAt == nil ? "PAUSED" : "IN PROGRESS")")
                    .kmText(.label, color: .kmLime)
                    .padding(.top, 14)

                TimelineView(.periodic(from: .now, by: 1)) { context in
                    metricsCard(elapsed: elapsed(at: context.date))
                }
                .padding(.top, 28)

                VStack(alignment: .leading, spacing: 14) {
                    KMSectionLabel("Keep it easy", color: .kmLime)
                    Text("A conversational pace is the goal.").kmText(.body)
                }
                .padding(18)
                .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
                .background(Color.kmSurfaceRaised, in: .rect(cornerRadius: KM.cardRadius))
                .padding(.top, 20)

                HStack(spacing: 14) {
                    Button(resumedAt == nil ? "Resume run" : "Pause run", action: togglePause)
                        .buttonStyle(RunButtonStyle(isPrimary: false))
                    Button("Finish run", action: onFinish)
                        .buttonStyle(RunButtonStyle(isPrimary: true))
                }
                .padding(.top, 39)

                Text("GPS connected").kmText(.caption, color: .kmTextSecondary)
                    .padding(.top, 28)
            }
            .padding(.horizontal, KM.screenPadding)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(Color.kmBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    private func elapsed(at date: Date) -> TimeInterval {
        accumulated + (resumedAt.map { date.timeIntervalSince($0) } ?? 0)
    }

    private func togglePause() {
        if let resumedAt {
            accumulated += Date.now.timeIntervalSince(resumedAt)
            self.resumedAt = nil
        } else {
            resumedAt = .now
        }
    }

    private func metricsCard(elapsed: TimeInterval) -> some View {
        let seconds = Int(elapsed)
        let km = Double(seconds) / Double(paceSecondsPerKm)
        return VStack(spacing: 0) {
            KMSectionLabel("Elapsed time").padding(.top, 8)
            Text(Format.clock(seconds)).kmText(.number)
                .monospacedDigit()
                .padding(.top, 12)

            Rectangle().fill(Color.kmStroke).frame(height: 1).padding(.vertical, 24)

            HStack(alignment: .top) {
                metric("Distance", value: String(format: "%.2f", km), unit: "km")
                metric("Pace", value: "\(paceSecondsPerKm / 60):\(String(format: "%02d", paceSecondsPerKm % 60))", unit: "/ km")
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
        .shadow(color: .black.opacity(0.22), radius: 8, y: 4)
    }

    private func metric(_ label: String, value: String, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            KMSectionLabel(label)
            Text(value).kmText(.number).monospacedDigit()
            Text(unit).kmText(.caption, color: .kmTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

private struct RunButtonStyle: ButtonStyle {
    let isPrimary: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .kmText(.bodyStrong, color: isPrimary ? .kmOnLime : .kmText)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(isPrimary ? Color.kmLime : Color.kmSurfaceRaised, in: .rect(cornerRadius: KM.cardRadius))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

#Preview("Run tracking") {
    NavigationStack { RunTrackingView(onFinish: {}) }.previewEnvironment()
}
