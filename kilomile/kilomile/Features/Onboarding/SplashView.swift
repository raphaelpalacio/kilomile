import SwiftUI

/// 01 · Splash
struct SplashView: View {
    var body: some View {
        ZStack {
            Color.kmBackground.ignoresSafeArea()

            VStack(spacing: 14) {
                KMLogoMark(size: 56)
                Text("kilomile").kmText(.display)
                Text("RUN STRONG. LIFT LONG.").kmText(.label, color: .kmTextSecondary)
            }

            VStack {
                Spacer()
                Text("TRAIN FOR THE WHOLE YOU")
                    .kmText(.label, color: .kmTextTertiary)
                    .padding(.bottom, 48)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview("Splash") { SplashView().previewEnvironment() }
