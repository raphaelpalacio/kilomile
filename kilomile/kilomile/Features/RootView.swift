import SwiftUI

struct RootView: View {
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @State private var model = AppModel()
    @State private var store = TrainingStore()
    @State private var showsSplash = true

    var body: some View {
        ZStack {
            if hasOnboarded {
                MainTabView()
            } else {
                OnboardingFlow { hasOnboarded = true }
            }

            if showsSplash {
                SplashView()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .environment(model)
        .environment(store)
        .task {
            #if DEBUG
            if UserDefaults.standard.bool(forKey: "debugSkipSplash") { showsSplash = false; return }
            #endif
            try? await Task.sleep(for: .seconds(1.4))
            withAnimation(.easeOut(duration: 0.4)) { showsSplash = false }
        }
    }
}

enum OnboardingStep: Hashable {
    case ageGate, goal, schedule, bodyStats, healthCheck, connect, planReady
}

/// Welcome → seven onboarding questions → main app.
struct OnboardingFlow: View {
    let onFinish: () -> Void
    @State private var path: [OnboardingStep] = OnboardingFlow.initialPath()

    /// DEBUG only: `-debugOnboardingStep N` (1...7) launches deep into the flow for visual checks.
    private static func initialPath() -> [OnboardingStep] {
        #if DEBUG
        let all: [OnboardingStep] = [.ageGate, .goal, .schedule, .bodyStats, .healthCheck, .connect, .planReady]
        let n = UserDefaults.standard.integer(forKey: "debugOnboardingStep")
        if (1...all.count).contains(n) { return Array(all.prefix(n)) }
        #endif
        return []
    }

    var body: some View {
        NavigationStack(path: $path) {
            WelcomeView { path.append(.ageGate) }
                .navigationDestination(for: OnboardingStep.self) { step in
                    switch step {
                    case .ageGate: AgeGateView { path.append(.goal) }
                    case .goal: GoalView { path.append(.schedule) }
                    case .schedule: ScheduleView { path.append(.bodyStats) }
                    case .bodyStats: BodyStatsView { path.append(.healthCheck) }
                    case .healthCheck: HealthCheckView { path.append(.connect) }
                    case .connect: ConnectServicesView { path.append(.planReady) }
                    case .planReady: PlanReadyView(onContinue: onFinish)
                    }
                }
        }
        .tint(Color.kmText)
    }
}

#Preview("Root") {
    RootView()
}

#Preview("Onboarding flow") {
    OnboardingFlow(onFinish: {}).previewEnvironment()
}
