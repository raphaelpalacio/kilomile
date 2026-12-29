import SwiftUI

/// 07 · Health check
struct HealthCheckView: View {
    @Environment(AppModel.self) private var model
    let onContinue: () -> Void

    var body: some View {
        @Bindable var model = model

        OnboardingScaffold(
            step: 5,
            title: "A quick health check",
            subtitle: "Your safety comes first. Answer honestly; you can update this later.",
            onContinue: onContinue
        ) {
            VStack(alignment: .leading, spacing: 0) {
                question("Are you currently pregnant?", isYes: $model.isPregnant)

                Rectangle().fill(Color.kmStroke).frame(height: 1)
                    .padding(.vertical, 32)

                question("Any medical conditions that\naffect exercise?", isYes: $model.hasMedicalCondition)

                Text("If yes, check with a healthcare professional before starting a new plan.")
                    .kmText(.caption, color: .kmTextSecondary)
                    .padding(.top, 32)

                if model.trainingOnlyMode {
                    Text("We’ll set you up in training-only mode, with no calorie targets.")
                        .kmText(.caption, color: .kmLime)
                        .padding(.top, 12)
                }
            }
        }
    }

    private func question(_ text: String, isYes: Binding<Bool>) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(text).kmText(.heading)
            HStack(spacing: 14) {
                KMAnswerTile(title: "No", isSelected: !isYes.wrappedValue) { isYes.wrappedValue = false }
                KMAnswerTile(title: "Yes", isSelected: isYes.wrappedValue) { isYes.wrappedValue = true }
            }
        }
    }
}

#Preview("Health check") {
    NavigationStack { HealthCheckView(onContinue: {}) }.previewEnvironment()
}
