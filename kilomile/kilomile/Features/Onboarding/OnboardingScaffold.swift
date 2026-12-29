import SwiftUI

let onboardingTotalSteps = 7

/// Shared onboarding chrome: system back button, "N OF 7", a lime progress bar and a
/// bottom-anchored primary button (with an optional text button underneath).
private struct OnboardingChrome: ViewModifier {
    let step: Int
    var total = onboardingTotalSteps
    var buttonTitle = "Continue"
    var canContinue = true
    var showsBackButton = true
    var skipTitle: String?
    var onSkip: (() -> Void)?
    let onContinue: () -> Void

    func body(content: Content) -> some View {
        content
            .background(Color.kmBackground.ignoresSafeArea())
            .safeAreaInset(edge: .top, spacing: 0) {
                KMProgressBar(value: Double(step) / Double(total))
                    .padding(.horizontal, KM.screenPadding)
                    .padding(.top, 4)
                    .background(Color.kmBackground)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: 14) {
                    Button(buttonTitle, action: onContinue)
                        .buttonStyle(.kmPrimary)
                        .disabled(!canContinue)
                    if let skipTitle, let onSkip {
                        Button(skipTitle, action: onSkip)
                            .kmText(.label, color: .kmTextSecondary)
                    }
                }
                .padding(.horizontal, KM.screenPadding)
                .padding(.top, 12)
                .padding(.bottom, 8)
                .background(Color.kmBackground)
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(!showsBackButton)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("\(step) OF \(total)")
                        .kmText(.label, color: .kmTextSecondary)
                        .accessibilityLabel("Step \(step) of \(total)")
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
    }
}

extension View {
    func onboardingChrome(
        step: Int,
        total: Int = onboardingTotalSteps,
        buttonTitle: String = "Continue",
        canContinue: Bool = true,
        showsBackButton: Bool = true,
        skipTitle: String? = nil,
        onSkip: (() -> Void)? = nil,
        onContinue: @escaping () -> Void
    ) -> some View {
        modifier(OnboardingChrome(
            step: step,
            total: total,
            buttonTitle: buttonTitle,
            canContinue: canContinue,
            showsBackButton: showsBackButton,
            skipTitle: skipTitle,
            onSkip: onSkip,
            onContinue: onContinue
        ))
    }
}

/// A standard onboarding question: title, subtitle and content, left-aligned.
struct OnboardingScaffold<Content: View>: View {
    let step: Int
    var total = onboardingTotalSteps
    let title: String
    let subtitle: String
    var buttonTitle = "Continue"
    var canContinue = true
    var skipTitle: String?
    var onSkip: (() -> Void)?
    let onContinue: () -> Void
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).kmText(.display)
                    .padding(.top, 24)
                Text(subtitle).kmText(.body, color: .kmTextSecondary)
                    .padding(.top, 12)
                content
                    .padding(.top, 40)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, KM.screenPadding)
        }
        .scrollBounceBehavior(.basedOnSize)
        .onboardingChrome(
            step: step,
            total: total,
            buttonTitle: buttonTitle,
            canContinue: canContinue,
            skipTitle: skipTitle,
            onSkip: onSkip,
            onContinue: onContinue
        )
    }
}

#Preview("Scaffold") {
    NavigationStack {
        OnboardingScaffold(step: 2, title: "Title", subtitle: "Subtitle goes here.", onContinue: {}) {
            Text("Content").kmText(.body)
        }
    }
    .previewEnvironment()
}
