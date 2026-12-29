import SwiftUI

/// 04 · Your goal
struct GoalView: View {
    @Environment(AppModel.self) private var model
    let onContinue: () -> Void

    var body: some View {
        OnboardingScaffold(
            step: 2,
            title: "What moves you?",
            subtitle: "Choose the goal that feels most like you.",
            onContinue: onContinue
        ) {
            VStack(spacing: 12) {
                ForEach(TrainingGoal.allCases) { goal in
                    KMChoiceCard(
                        title: goal.title,
                        subtitle: goal.subtitle,
                        isSelected: model.goal == goal
                    ) { model.goal = goal }
                }
            }
        }
    }
}

#Preview("Goal") {
    NavigationStack { GoalView(onContinue: {}) }.previewEnvironment()
}
