import SwiftUI

/// Plan builder · Choose a plan
struct PlanBuilderView: View {
    @Binding var path: [PlanRoute]

    private struct Option: Identifiable {
        let number: String
        let title: String
        let subtitle: String
        let route: PlanRoute
        var id: String { number }
    }

    private let options: [Option] = [
        .init(number: "01", title: "Build a running plan", subtitle: "Goals, days and distance", route: .run(.goal)),
        .init(number: "02", title: "Build a lifting plan", subtitle: "Focus, equipment and sessions", route: .lift(.goal)),
        .init(number: "03", title: "Build a nutrition plan", subtitle: "Weight goal, calories and meals", route: .nutrition(.weightGoal)),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Build your plans").kmText(.display)
                Text("A little structure for every part of your training.")
                    .kmText(.body, color: .kmTextSecondary)
                    .padding(.top, 12)

                VStack(spacing: 16) {
                    ForEach(options) { option in
                        NavigationLink(value: option.route) {
                            HStack {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(option.number).kmText(.label, color: .kmLime)
                                    Text(option.title).kmText(.heading)
                                    Text(option.subtitle).kmText(.caption, color: .kmTextSecondary)
                                }
                                Spacer(minLength: 8)
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(Color.kmText)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, minHeight: 100, alignment: .leading)
                            .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 40)

                Text("Each plan can be edited whenever life changes.")
                    .kmText(.caption, color: .kmTextSecondary)
                    .padding(.top, 36)
            }
            .padding(.horizontal, KM.screenPadding)
            .padding(.top, 24)
        }
        .background(Color.kmBackground.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            Rectangle().fill(Color.kmStroke).frame(height: 1)
                .padding(.horizontal, KM.screenPadding)
                .background(Color.kmBackground)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button("Back to weekly plan") { path.removeAll() }
                .buttonStyle(.kmPrimary)
                .padding(.horizontal, KM.screenPadding)
                .padding(.top, 12)
                .padding(.bottom, 8)
                .background(Color.kmBackground)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Text("PLAN BUILDER").kmText(.label, color: .kmTextSecondary)
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
    }
}

#Preview("Plan builder") {
    @Previewable @State var path: [PlanRoute] = []
    NavigationStack { PlanBuilderView(path: $path) }.previewEnvironment()
}
