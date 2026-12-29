import SwiftUI

// Step lists mirror the frame order in Figma (frames.md).

enum RunPlanStep: Int, CaseIterable, Hashable {
    case goal, startingPoint, schedule, preferences, review
    var title: String {
        switch self {
        case .goal: "Goal"
        case .startingPoint: "Starting point"
        case .schedule: "Schedule"
        case .preferences: "Preferences"
        case .review: "Review"
        }
    }
    var next: RunPlanStep? { RunPlanStep(rawValue: rawValue + 1) }
}

enum LiftPlanStep: Int, CaseIterable, Hashable {
    case goal, experienceAndEquipment, schedule, sessions, review
    var title: String {
        switch self {
        case .goal: "Goal"
        case .experienceAndEquipment: "Experience and equipment"
        case .schedule: "Schedule"
        case .sessions: "Sessions"
        case .review: "Review"
        }
    }
    var next: LiftPlanStep? { LiftPlanStep(rawValue: rawValue + 1) }
}

enum NutritionPlanStep: Int, CaseIterable, Hashable {
    case weightGoal, pace, foodPreferences, mealRhythm, calorieEstimate, sampleDay, mealWeek
    var title: String {
        switch self {
        case .weightGoal: "Weight goal"
        case .pace: "Pace"
        case .foodPreferences: "Food preferences"
        case .mealRhythm: "Meal rhythm"
        case .calorieEstimate: "Calorie estimate"
        case .sampleDay: "Sample day"
        case .mealWeek: "Meal week"
        }
    }
    var next: NutritionPlanStep? { NutritionPlanStep(rawValue: rawValue + 1) }
}

/// Routes a `PlanRoute` to its screen.
struct PlanRouteView: View {
    let route: PlanRoute
    @Binding var path: [PlanRoute]

    var body: some View {
        switch route {
        case .builder:
            PlanBuilderView(path: $path)
        case .run(let step):
            switch step {
            case .goal:
                RunGoalView { path.append(.run(.startingPoint)) }
            case .startingPoint:
                RunStartingPointView { path.append(.run(.schedule)) }
            default:
                PlanStepPlaceholder(
                    flow: "Run plan", step: step.title,
                    index: step.rawValue + 1, total: RunPlanStep.allCases.count,
                    isLast: step.next == nil,
                    onContinue: { advance(to: step.next.map { .run($0) }) }
                )
            }
        case .lift(let step):
            PlanStepPlaceholder(
                flow: "Lift plan", step: step.title,
                index: step.rawValue + 1, total: LiftPlanStep.allCases.count,
                isLast: step.next == nil,
                onContinue: { advance(to: step.next.map { .lift($0) }) }
            )
        case .nutrition(let step):
            PlanStepPlaceholder(
                flow: "Nutrition plan", step: step.title,
                index: step.rawValue + 1, total: NutritionPlanStep.allCases.count,
                isLast: step.next == nil,
                onContinue: { advance(to: step.next.map { .nutrition($0) }) }
            )
        }
    }

    /// Next step, or back to the plan builder once a flow is finished.
    private func advance(to next: PlanRoute?) {
        if let next {
            path.append(next)
        } else {
            path = [.builder]
        }
    }
}

/// Stand-in for Figma frames that haven't been imported yet (Figma MCP rate limit).
struct PlanStepPlaceholder: View {
    let flow: String
    let step: String
    let index: Int
    let total: Int
    let isLast: Bool
    let onContinue: () -> Void

    var body: some View {
        ContentUnavailableView(
            "\(flow) · \(step)",
            systemImage: "hammer",
            description: Text("This screen hasn’t been built yet. Its Figma frame still needs to be imported.")
        )
        .foregroundStyle(Color.kmTextSecondary)
        .onboardingChrome(
            step: index,
            total: total,
            buttonTitle: isLast ? "Done" : "Continue",
            onContinue: onContinue
        )
    }
}

#Preview("Plan step placeholder") {
    NavigationStack {
        PlanStepPlaceholder(flow: "Lift plan", step: "Goal", index: 1, total: 5, isLast: false, onContinue: {})
    }
    .previewEnvironment()
}
