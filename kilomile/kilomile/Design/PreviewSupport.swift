import SwiftUI

/// Gives previews the same environment and appearance as the running app.
private struct PreviewEnvironment: ViewModifier {
    @State private var model = AppModel()
    @State private var store = TrainingStore()

    func body(content: Content) -> some View {
        content
            .environment(model)
            .environment(store)
            .preferredColorScheme(.dark)
    }
}

extension View {
    /// Use in `#Preview` blocks: injects `AppModel` + `TrainingStore` and forces dark mode.
    func previewEnvironment() -> some View {
        modifier(PreviewEnvironment())
    }
}

#Preview("Components") {
    ScrollView {
        VStack(alignment: .leading, spacing: 16) {
            KMSectionLabel("Section label", color: .kmLime)
            KMChoiceCard(title: "Selected", subtitle: "Choice card", isSelected: true) {}
            KMChoiceCard(title: "Unselected", subtitle: "Choice card", isSelected: false) {}
            HStack {
                KMAnswerTile(title: "No", isSelected: true) {}
                KMAnswerTile(title: "Yes", isSelected: false) {}
            }
            KMProgressBar(value: 0.4)
            HStack {
                KMLogoMark(size: 56)
                CalorieRing(progress: 0.75) { Text("75%").kmText(.heading) }
                    .frame(width: 112, height: 112)
            }
            Button("Primary") {}.buttonStyle(.kmPrimary)
            Button("Secondary") {}.buttonStyle(.kmSecondary)
            KMCard { Text("Card").kmText(.body) }
        }
        .padding(KM.screenPadding)
    }
    .background(Color.kmBackground)
    .previewEnvironment()
}
