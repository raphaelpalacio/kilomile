import SwiftUI

/// 05 · Weekly schedule
struct ScheduleView: View {
    @Environment(AppModel.self) private var model
    let onContinue: () -> Void

    private let options = Array(2...6)

    var body: some View {
        OnboardingScaffold(
            step: 3,
            title: "Make it fit",
            subtitle: "How many days can you train each week?",
            onContinue: onContinue
        ) {
            VStack(alignment: .leading, spacing: 0) {
                KMSectionLabel("Training days")

                HStack(spacing: 11) {
                    ForEach(options, id: \.self) { count in
                        Button {
                            model.trainingDays = count
                        } label: {
                            Text("\(count)")
                                .kmText(.heading, color: model.trainingDays == count ? .kmOnLime : .kmText)
                                .frame(maxWidth: .infinity, minHeight: 60)
                                .background(
                                    model.trainingDays == count ? Color.kmLime : Color.kmSurface,
                                    in: .rect(cornerRadius: KM.cardRadius)
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(count) days")
                        .accessibilityAddTraits(model.trainingDays == count ? .isSelected : [])
                    }
                }
                .padding(.top, 14)

                Text("\(model.trainingDays) days a week").kmText(.heading)
                    .padding(.top, 33)
                Text(rhythmNote).kmText(.body, color: .kmTextSecondary)
                    .padding(.top, 8)

                KMCard(padding: 18) {
                    VStack(alignment: .leading, spacing: 14) {
                        KMSectionLabel("A good start", color: .kmLime)
                        Text("\(model.plannedRuns) runs  +  \(model.plannedLifts) lifts").kmText(.heading)
                        Text("You can adjust your schedule anytime.").kmText(.caption, color: .kmTextSecondary)
                    }
                }
                .padding(.top, 40)
            }
        }
    }

    private var rhythmNote: String {
        switch model.trainingDays {
        case 2: "A gentle start that’s easy to keep."
        case 3: "A steady rhythm with plenty of recovery."
        case 4: "A balanced rhythm with room to recover."
        case 5: "A committed week. Rest days still count."
        default: "A big week. Listen to your body."
        }
    }
}

#Preview("Schedule") {
    NavigationStack { ScheduleView(onContinue: {}) }.previewEnvironment()
}
