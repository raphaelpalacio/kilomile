import SwiftUI

/// 10 · Today
struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Environment(TrainingStore.self) private var store
    @Binding var selection: AppTab
    @State private var path: [WorkoutRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    workoutCard.padding(.top, 28)
                    fuelSection.padding(.top, 28)
                }
                .padding(.horizontal, KM.screenPadding)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .background(Color.kmBackground.ignoresSafeArea())
            .navigationTitle("Today")
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: WorkoutRoute.self) { route in
                switch route {
                case .lift: LiftLoggerView(onFinish: finishLift)
                case .liftComplete(let summary): WorkoutCompleteView(summary: summary, onDone: { path.removeAll() })
                case .run: RunTrackingView(onFinish: finish)
                }
            }
        }
    }

    private func finishLift(_ summary: WorkoutSummary) {
        store.completedWeekdays.insert(TrainingStore.weekdayIndex(of: .now))
        path = [.liftComplete(summary)]
    }

    private func finish() {
        store.completedWeekdays.insert(TrainingStore.weekdayIndex(of: .now))
        path.removeAll()
    }

    // MARK: Header

    private var header: some View {
        @Bindable var model = model
        return TabHeader(
            caption: Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()),
            title: greeting,
            subtitle: "Your week is off to a strong start."
        ) {
            Menu {
                Toggle("Hide calorie numbers", isOn: $model.hideCalories)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.kmLime)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("More options")
        }
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: .now) {
        case 5..<12: "Good morning."
        case 12..<18: "Good afternoon."
        default: "Good evening."
        }
    }

    // MARK: Workout card

    @ViewBuilder
    private var workoutCard: some View {
        let session = store.todaysSession
        let isDone = store.completedWeekdays.contains(session.weekdayIndex)

        VStack(alignment: .leading, spacing: 0) {
            KMSectionLabel(session.kind == .rest ? "Today" : "Today’s workout", color: .kmLime)
            Text(session.title).kmText(.heading).padding(.top, 14)
            Text(detail(for: session)).kmText(.body, color: .kmTextSecondary).padding(.top, 8)

            Rectangle().fill(Color.kmStroke).frame(height: 1).padding(.top, 20)

            HStack {
                Text(isDone ? "Completed" : session.kind.tagline).kmText(.label)
                Spacer()
                if session.kind != .rest && !isDone {
                    Button {
                        path.append(session.kind == .lift ? .lift : .run)
                    } label: {
                        Label("View workout", systemImage: "arrow.right")
                            .labelStyle(TrailingIconLabelStyle())
                    }
                    .kmText(.label, color: .kmLime)
                }
            }
            .padding(.top, 20)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
        .shadow(color: .black.opacity(0.22), radius: 8, y: 4)
    }

    private func detail(for session: PlannedSession) -> String {
        switch session.kind {
        case .lift: "\(session.minutes) min  ·  5 exercises"
        case .run: "\(session.minutes) min  ·  Outdoor"
        case .rest: session.note
        }
    }

    // MARK: Fuel today

    private var fuelSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Fuel today").kmText(.heading)
                Spacer()
                Button {
                    selection = .log
                } label: {
                    Label("View log", systemImage: "arrow.right").labelStyle(TrailingIconLabelStyle())
                }
                .kmText(.label, color: .kmTextSecondary)
            }

            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 28) {
                    CalorieRing(progress: store.kcalProgress) {
                        VStack(spacing: 2) {
                            Text(model.hideCalories ? "•••" : Format.number(store.eatenKcal)).kmText(.heading)
                            Text("KCAL").kmText(.label, color: .kmTextSecondary)
                        }
                    }
                    .frame(width: 112, height: 112)

                    VStack(alignment: .leading, spacing: 0) {
                        Text(model.hideCalories ? "Daily target" : "\(Format.number(store.targets.kcal)) kcal goal")
                            .kmText(.bodyStrong)
                        Text(model.hideCalories ? "Macros only" : "\(Format.number(max(0, store.targets.kcal - store.eatenKcal))) remaining")
                            .kmText(.caption, color: .kmTextSecondary)
                            .padding(.top, 10)
                        VStack(spacing: 8) {
                            macroRow("Protein", store.eatenProtein, store.targets.protein)
                            macroRow("Carbs", store.eatenCarbs, store.targets.carbs)
                            macroRow("Fat", store.eatenFat, store.targets.fat)
                        }
                        .padding(.top, 14)
                    }
                }

                Rectangle().fill(Color.kmStroke).frame(height: 1).padding(.top, 22)
                Text("A little fuel goes a long way.").kmText(.caption, color: .kmTextSecondary)
                    .padding(.top, 18)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
            .shadow(color: .black.opacity(0.22), radius: 8, y: 4)
        }
    }

    private func macroRow(_ name: String, _ value: Int, _ goal: Int) -> some View {
        HStack {
            Text(name).kmText(.caption, color: .kmTextSecondary)
            Spacer(minLength: 8)
            Text("\(value) / \(goal) g").kmText(.label)
        }
    }
}

/// Circular progress ring with centered content.
struct CalorieRing<Center: View>: View {
    let progress: Double
    @ViewBuilder var center: Center

    var body: some View {
        ZStack {
            Circle().stroke(Color.kmStroke, lineWidth: 10)
            Circle()
                .trim(from: 0, to: max(0, min(1, progress)))
                .stroke(Color.kmLime, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
            center
        }
        .padding(5)
        .accessibilityElement(children: .combine)
        .accessibilityValue("\(Int(progress * 100)) percent of calorie goal")
    }
}

/// Label with the icon after the text (e.g. "View log →").
struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.title
            configuration.icon.font(.system(size: 11, weight: .bold))
        }
    }
}

#Preview("Today") {
    @Previewable @State var tab: AppTab = .today
    TodayView(selection: $tab).previewEnvironment()
}
