import SwiftUI

/// Run plan · Goal
struct RunGoalView: View {
    @Environment(TrainingStore.self) private var store
    let onContinue: () -> Void

    var body: some View {
        OnboardingScaffold(
            step: 1,
            total: RunPlanStep.allCases.count,
            title: "Choose your goal",
            subtitle: "What would you like your running plan to do?",
            onContinue: onContinue
        ) {
            VStack(spacing: 12) {
                ForEach(RunGoal.allCases) { goal in
                    KMChoiceCard(
                        title: goal.title,
                        subtitle: goal.subtitle,
                        isSelected: store.runGoal == goal
                    ) { store.runGoal = goal }
                }
            }
        }
    }
}

/// Run plan · Starting point
struct RunStartingPointView: View {
    @Environment(TrainingStore.self) private var store
    let onContinue: () -> Void

    private let longestRunOptions = ["Under 3 km", "3–5 km", "5–10 km", "10 km or more"]

    var body: some View {
        OnboardingScaffold(
            step: 2,
            total: RunPlanStep.allCases.count,
            title: "Your starting point",
            subtitle: "Tell us what running looks like for you now.",
            onContinue: onContinue
        ) {
            @Bindable var store = store

            VStack(alignment: .leading, spacing: 12) {
                ForEach(RunExperience.allCases) { experience in
                    KMChoiceCard(
                        title: experience.title,
                        subtitle: experience.subtitle,
                        isSelected: store.runExperience == experience
                    ) { store.runExperience = experience }
                }

                KMSectionLabel("Longest recent run").padding(.top, 14)

                Menu {
                    Picker("Longest recent run", selection: $store.longestRecentRun) {
                        ForEach(longestRunOptions, id: \.self) { Text($0).tag($0) }
                    }
                } label: {
                    HStack {
                        Text(store.longestRecentRun).kmText(.bodyStrong)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Color.kmTextSecondary)
                    }
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
                }
            }
        }
    }
}

#Preview("Run plan · Goal") {
    NavigationStack { RunGoalView(onContinue: {}) }.previewEnvironment()
}

#Preview("Run plan · Starting point") {
    NavigationStack { RunStartingPointView(onContinue: {}) }.previewEnvironment()
}
