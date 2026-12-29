import SwiftUI

/// 02 · Welcome
struct WelcomeView: View {
    let onGetStarted: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                KMLogoMark(size: 28)
                Text("kilomile").kmText(.heading)
            }
            .padding(.top, 8)

            VStack(alignment: .leading, spacing: 0) {
                Text("Run far.\nLift strong.").kmText(.display)
                Text("Training and nutrition, working together for the athlete you are.")
                    .kmText(.heading, color: .kmTextSecondary)
                    .fontWeight(.regular)
                    .padding(.top, 20)
            }
            .padding(.top, 96)

            KMCard(padding: 24) {
                VStack(alignment: .leading, spacing: 0) {
                    KMSectionLabel("Built for both", color: .kmLime)
                    HStack(alignment: .top, spacing: 0) {
                        stat(value: "01", label: "RUN")
                        Rectangle().fill(Color.kmStroke).frame(width: 1, height: 92)
                        stat(value: "02", label: "LIFT")
                            .padding(.leading, 26)
                    }
                    .padding(.top, 24)
                    Text("One balanced plan.").kmText(.body, color: .kmTextSecondary)
                        .padding(.top, 24)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 60)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, KM.screenPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.kmBackground.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button("Get started", action: onGetStarted)
                .buttonStyle(.kmPrimary)
                .padding(.horizontal, KM.screenPadding)
                .padding(.bottom, 8)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func stat(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(value).kmText(.number)
            Text(label).kmText(.bodyStrong, color: .kmTextSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Welcome") { NavigationStack { WelcomeView(onGetStarted: {}) }.previewEnvironment() }
