import SwiftUI

struct WorkoutSummary: Hashable {
    var title: String
    var durationSeconds: Int
    var volumeKg: Int
}

/// 12 · Workout complete · supporting state
struct WorkoutCompleteView: View {
    let summary: WorkoutSummary
    let onDone: () -> Void

    var body: some View {
        ZStack {
            Color.kmBackground.ignoresSafeArea()
            KMCard(padding: 24) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("WORKOUT COMPLETE").kmText(.label, color: .kmLime)
                    Text("Strong work.").kmText(.display).padding(.top, 8)
                    Text(summary.title).kmText(.body, color: .kmTextSecondary).padding(.top, 14)

                    Rectangle().fill(Color.kmStroke).frame(height: 1).padding(.top, 22)

                    HStack(alignment: .top) {
                        stat("DURATION", value: Format.clock(summary.durationSeconds), unit: "min")
                        stat("VOLUME", value: Format.number(summary.volumeKg), unit: "kg lifted")
                    }
                    .padding(.top, 22)

                    Button("Done", action: onDone)
                        .buttonStyle(.kmPrimary)
                        .padding(.top, 28)
                }
            }
            .shadow(color: .black.opacity(0.22), radius: 16, y: 4)
            .padding(.horizontal, KM.screenPadding)
        }
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
    }

    private func stat(_ label: String, value: String, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).kmText(.label, color: .kmTextSecondary)
            Text(value).kmText(.heading).fontDesign(.monospaced)
            Text(unit).kmText(.caption, color: .kmTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview("Workout complete") {
    WorkoutCompleteView(
        summary: WorkoutSummary(title: "Lower body strength", durationSeconds: 2538, volumeKg: 3240),
        onDone: {}
    )
    .previewEnvironment()
}
