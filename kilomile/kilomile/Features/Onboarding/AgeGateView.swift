import SwiftUI

/// 03 · Age gate
struct AgeGateView: View {
    @Environment(AppModel.self) private var model
    let onContinue: () -> Void

    var body: some View {
        @Bindable var model = model

        OnboardingScaffold(
            step: 1,
            title: "First, your age",
            subtitle: "Kilomile is designed for adults aged 18 and over.",
            canContinue: model.isAdult == true,
            onContinue: onContinue
        ) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Are you 18 or older?").kmText(.heading)
                    .padding(.bottom, 8)
                KMChoiceCard(
                    title: "Yes, I’m 18 or older",
                    subtitle: "Continue to your plan",
                    isSelected: model.isAdult == true
                ) { model.isAdult = true }
                KMChoiceCard(
                    title: "No, I’m under 18",
                    subtitle: "Kilomile is not available yet",
                    isSelected: model.isAdult == false
                ) { model.isAdult = false }
                Text("We use this to provide an age-appropriate experience.")
                    .kmText(.caption, color: .kmTextTertiary)
                    .padding(.top, 12)
            }
        }
    }
}

#Preview("Age gate") {
    NavigationStack { AgeGateView(onContinue: {}) }.previewEnvironment()
}
