import SwiftUI

/// 09 · Plan ready
struct PlanReadyView: View {
    @Environment(AppModel.self) private var model
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)

            Image("CelebrationRing")
                .resizable()
                .scaledToFit()
                .frame(width: 144, height: 144)
                .overlay {
                    Image(systemName: "checkmark")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(Color.kmLime)
                }
                .accessibilityHidden(true)

            Text("Your plan is ready.").kmText(.display)
                .multilineTextAlignment(.center)
                .padding(.top, 72)
            Text("A balanced week, built around you.").kmText(.body, color: .kmTextSecondary)
                .padding(.top, 16)

            KMCard(padding: 18) {
                VStack(alignment: .leading, spacing: 20) {
                    KMSectionLabel("Your starting week", color: .kmLime)
                    HStack {
                        Text("\(model.plannedRuns) runs")
                        Spacer()
                        Text("\(model.plannedLifts) lifts")
                        Spacer()
                        Text("\(model.restDays) rest")
                    }
                    .kmText(.heading)
                }
            }
            .padding(.top, 56)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, KM.screenPadding)
        .onboardingChrome(
            step: 7,
            buttonTitle: "See my plan",
            showsBackButton: false,
            onContinue: onContinue
        )
    }
}

#Preview("Plan ready") {
    NavigationStack { PlanReadyView(onContinue: {}) }.previewEnvironment()
}
