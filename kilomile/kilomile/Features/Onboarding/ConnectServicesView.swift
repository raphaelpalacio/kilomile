import SwiftUI

/// 08 · Connect services
struct ConnectServicesView: View {
    @Environment(AppModel.self) private var model
    let onContinue: () -> Void

    var body: some View {
        OnboardingScaffold(
            step: 6,
            title: "Bring your data",
            subtitle: "Connect your favorites for a fuller picture.",
            skipTitle: "Skip for now",
            onSkip: onContinue,
            onContinue: onContinue
        ) {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(ConnectedService.allCases) { service in
                    row(service)
                }
                Text("You choose what to share. You can connect later.")
                    .kmText(.caption, color: .kmTextTertiary)
                    .padding(.top, 24)
            }
        }
    }

    private func row(_ service: ConnectedService) -> some View {
        let isConnected = model.connected.contains(service)
        return HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(Color.kmSurfaceRaised)
                if let symbol = service.badgeSymbol {
                    Image(systemName: symbol).font(.system(size: 18, weight: .semibold))
                } else {
                    Text(service.badgeLetter).kmText(.heading)
                }
            }
            .foregroundStyle(Color.kmText)
            .frame(width: 44, height: 44)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                Text(service.name).kmText(.bodyStrong)
                Text(service.detail).kmText(.caption, color: .kmTextSecondary)
            }
            Spacer(minLength: 8)
            Button(isConnected ? "Connected" : "Connect") {
                // TODO: request HealthKit / OAuth authorization for `service`.
                model.toggle(service)
            }
            .kmText(.label, color: isConnected ? .kmTextSecondary : .kmLime)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, minHeight: 84)
        .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
    }
}

#Preview("Connect services") {
    NavigationStack { ConnectServicesView(onContinue: {}) }.previewEnvironment()
}
