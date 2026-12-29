import SwiftUI

enum AppTab: Hashable {
    case today, plan, log, progress
}

enum WorkoutRoute: Hashable {
    case lift, run
    case liftComplete(WorkoutSummary)
}

struct MainTabView: View {
    @State private var selection: AppTab = MainTabView.initialTab()

    /// DEBUG only: `-debugTab today|plan|log|progress`.
    private static func initialTab() -> AppTab {
        #if DEBUG
        switch UserDefaults.standard.string(forKey: "debugTab") {
        case "plan": return .plan
        case "log": return .log
        case "progress": return .progress
        default: break
        }
        #endif
        return .today
    }

    var body: some View {
        TabView(selection: $selection) {
            Tab("Today", systemImage: "house", value: AppTab.today) {
                TodayView(selection: $selection)
            }
            Tab("Plan", systemImage: "calendar", value: AppTab.plan) {
                WeeklyPlanView()
            }
            Tab("Log", systemImage: "plus", value: AppTab.log) {
                FoodLogView()
            }
            Tab("Progress", systemImage: "chart.xyaxis.line", value: AppTab.progress) {
                ProgressTabView()
            }
        }
        .tint(Color.kmLime)
        .toolbarBackground(Color.kmBackground, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}

/// Header used at the top of each tab: small caption, big title, optional subtitle.
struct TabHeader<Trailing: View>: View {
    let caption: String
    let title: String
    var subtitle: String?
    @ViewBuilder var trailing: Trailing

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(caption.uppercased()).kmText(.label, color: .kmTextSecondary)
            HStack(alignment: .firstTextBaseline) {
                Text(title).kmText(.display)
                Spacer(minLength: 8)
                trailing
            }
            .padding(.top, 8)
            if let subtitle {
                Text(subtitle).kmText(.body, color: .kmTextSecondary)
                    .padding(.top, 12)
            }
        }
    }
}

extension TabHeader where Trailing == EmptyView {
    init(caption: String, title: String, subtitle: String? = nil) {
        self.init(caption: caption, title: title, subtitle: subtitle) { EmptyView() }
    }
}

#Preview("Main tabs") {
    MainTabView().previewEnvironment()
}

#Preview("Tab header") {
    TabHeader(caption: "Your training", title: "Weekly plan", subtitle: "Subtitle")
        .padding(KM.screenPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.kmBackground)
        .previewEnvironment()
}
