import SwiftUI

enum PlanRoute: Hashable {
    case builder
    case run(RunPlanStep)
    case lift(LiftPlanStep)
    case nutrition(NutritionPlanStep)
}

/// 14 · Weekly plan
struct WeeklyPlanView: View {
    @Environment(TrainingStore.self) private var store
    @State private var weekOffset = 0
    @State private var path: [PlanRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TabHeader(caption: "Your training", title: "Weekly plan")

                    HStack {
                        Text(weekRange).kmText(.body, color: .kmTextSecondary)
                        Spacer()
                        weekButton("chevron.left", label: "Previous week") { weekOffset -= 1 }
                        weekButton("chevron.right", label: "Next week") { weekOffset += 1 }
                    }
                    .padding(.top, 16)

                    VStack(spacing: 8) {
                        ForEach(store.weekPlan.prefix(6)) { row($0) }
                    }
                    .padding(.top, 20)

                    if let sunday = store.weekPlan.last {
                        if sunday.kind == .rest {
                            Text("\(shortDay(sunday))   ·   \(sunday.title)")
                                .kmText(.caption, color: .kmTextSecondary)
                                .padding(.top, 20)
                        } else {
                            row(sunday).padding(.top, 8)
                        }
                    }

                    Button {
                        path.append(.builder)
                    } label: {
                        Label("Build your plans", systemImage: "arrow.right").labelStyle(TrailingIconLabelStyle())
                    }
                    .kmText(.label, color: .kmLime)
                    .padding(.top, 28)
                }
                .padding(.horizontal, KM.screenPadding)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .background(Color.kmBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: PlanRoute.self) { route in
                PlanRouteView(route: route, path: $path)
            }
        }
    }

    // MARK: Dates

    private var weekStart: Date {
        let base = TrainingStore.startOfWeek(containing: .now)
        return TrainingStore.calendar.date(byAdding: .weekOfYear, value: weekOffset, to: base) ?? base
    }

    private func date(for session: PlannedSession) -> Date {
        TrainingStore.calendar.date(byAdding: .day, value: session.weekdayIndex, to: weekStart) ?? weekStart
    }

    private var weekRange: String {
        let end = TrainingStore.calendar.date(byAdding: .day, value: 6, to: weekStart) ?? weekStart
        return "\(weekStart.formatted(.dateTime.month(.abbreviated).day())) – \(end.formatted(.dateTime.day()))"
    }

    private func shortDay(_ session: PlannedSession) -> String {
        date(for: session).formatted(.dateTime.weekday(.abbreviated).day()).uppercased()
    }

    private func isToday(_ session: PlannedSession) -> Bool {
        TrainingStore.calendar.isDateInToday(date(for: session))
    }

    // MARK: Rows

    private func weekButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.kmTextSecondary)
                .frame(width: 40, height: 32)
                .background(Color.kmSurfaceRaised, in: .capsule)
        }
        .accessibilityLabel(label)
    }

    private func row(_ session: PlannedSession) -> some View {
        let today = isToday(session)
        let day = date(for: session)
        return HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(day.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                    .kmText(.label, color: .kmTextSecondary)
                Text(day.formatted(.dateTime.day())).kmText(.heading)
            }
            .frame(width: 60, alignment: .leading)

            VStack(alignment: .leading, spacing: 8) {
                Text(session.title).kmText(.bodyStrong)
                Text(session.kind == .rest ? session.note : "\(session.minutes) min  ·  \(session.note)")
                    .kmText(.caption, color: .kmTextSecondary)
            }
            Spacer(minLength: 8)
            if today {
                Text("TODAY").kmText(.label, color: .kmLime)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
        .background(today ? Color.kmSurfaceRaised : Color.kmSurface, in: .rect(cornerRadius: KM.cardRadius))
        .overlay(RoundedRectangle(cornerRadius: KM.cardRadius).strokeBorder(today ? Color.kmLime : Color.clear))
        .accessibilityElement(children: .combine)
    }
}

#Preview("Weekly plan") {
    WeeklyPlanView().previewEnvironment()
}
