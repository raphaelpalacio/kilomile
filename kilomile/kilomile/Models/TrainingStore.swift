import SwiftUI
import Observation

// MARK: - Planned sessions

enum SessionKind: String {
    case lift, run, rest

    var tagline: String {
        switch self {
        case .lift: "Strength"
        case .run: "Run"
        case .rest: "Rest"
        }
    }

    var planLabel: String {
        switch self {
        case .lift: "Lift"
        case .run: "Run"
        case .rest: "Rest"
        }
    }
}

struct PlannedSession: Identifiable, Hashable {
    /// 0 = Monday … 6 = Sunday
    let weekdayIndex: Int
    let title: String
    let kind: SessionKind
    let minutes: Int
    let note: String
    var id: Int { weekdayIndex }
}

// MARK: - Food

enum Meal: String, CaseIterable, Identifiable {
    case breakfast, lunch, dinner, snacks
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}

struct FoodEntry: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var meal: Meal
    var kcal: Int
    var protein: Int = 0
    var carbs: Int = 0
    var fat: Int = 0
}

struct NutritionTargets {
    var kcal = 2200
    var protein = 140
    var carbs = 250
    var fat = 70
}

// MARK: - Lift workout

struct LiftSet: Identifiable {
    let id = UUID()
    var weight = ""
    var reps = ""
    var isDone = false
}

struct LiftExercise: Identifiable {
    let id = UUID()
    var name: String
    var targetSets: Int
    var targetReps: Int
    var sets: [LiftSet]
}

// MARK: - Plan builder drafts

enum RunGoal: String, CaseIterable, Identifiable {
    case fiveK, tenK, farther, regularly
    var id: String { rawValue }
    var title: String {
        switch self {
        case .fiveK: "Run a stronger 5K"
        case .tenK: "Train for a 10K"
        case .farther: "Run farther"
        case .regularly: "Run regularly"
        }
    }
    var subtitle: String {
        switch self {
        case .fiveK: "Build consistency and endurance"
        case .tenK: "Build toward a longer race"
        case .farther: "Grow your comfortable distance"
        case .regularly: "Create a steady running habit"
        }
    }
}

enum RunExperience: String, CaseIterable, Identifiable {
    case new, some, regular
    var id: String { rawValue }
    var title: String {
        switch self {
        case .new: "New to running"
        case .some: "1–2 runs per week"
        case .regular: "3+ runs per week"
        }
    }
    var subtitle: String {
        switch self {
        case .new: "I’m just getting started"
        case .some: "I run regularly, with room to grow"
        case .regular: "I already have a routine"
        }
    }
}

// MARK: - Store

@MainActor
@Observable
final class TrainingStore {
    // Week plan: Monday … Sunday. Sample data until the plan engine exists.
    let weekPlan: [PlannedSession] = [
        .init(weekdayIndex: 0, title: "Lower body strength", kind: .lift, minutes: 45, note: "Lift"),
        .init(weekdayIndex: 1, title: "Easy run", kind: .run, minutes: 35, note: "Run"),
        .init(weekdayIndex: 2, title: "Rest & recover", kind: .rest, minutes: 0, note: "Make space to recharge"),
        .init(weekdayIndex: 3, title: "Upper body strength", kind: .lift, minutes: 40, note: "Lift"),
        .init(weekdayIndex: 4, title: "Rest day", kind: .rest, minutes: 0, note: "Easy movement, if you like"),
        .init(weekdayIndex: 5, title: "Long run", kind: .run, minutes: 55, note: "Run"),
        .init(weekdayIndex: 6, title: "Rest day", kind: .rest, minutes: 0, note: "Easy movement, if you like"),
    ]

    var completedWeekdays: Set<Int> = []

    // Nutrition
    var targets = NutritionTargets()
    var foodEntries: [FoodEntry] = [
        .init(name: "Oats, berries & yogurt", meal: .breakfast, kcal: 520, protein: 28, carbs: 78, fat: 12),
        .init(name: "Chicken grain bowl", meal: .lunch, kcal: 680, protein: 48, carbs: 74, fat: 20),
        .init(name: "Snacks", meal: .snacks, kcal: 440, protein: 22, carbs: 34, fat: 20),
    ]

    // Plan builder
    var runGoal: RunGoal = .fiveK
    var runExperience: RunExperience = .some
    var longestRecentRun = "3–5 km"

    // MARK: Calendar helpers

    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .iso8601) // weeks start on Monday
        calendar.locale = .current
        return calendar
    }()

    /// 0 = Monday … 6 = Sunday
    static func weekdayIndex(of date: Date) -> Int {
        (calendar.component(.weekday, from: date) + 5) % 7
    }

    static func startOfWeek(containing date: Date) -> Date {
        calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date)
    }

    var todaysSession: PlannedSession { weekPlan[Self.weekdayIndex(of: .now)] }

    // MARK: Nutrition

    var eatenKcal: Int { foodEntries.reduce(0) { $0 + $1.kcal } }
    var eatenProtein: Int { foodEntries.reduce(0) { $0 + $1.protein } }
    var eatenCarbs: Int { foodEntries.reduce(0) { $0 + $1.carbs } }
    var eatenFat: Int { foodEntries.reduce(0) { $0 + $1.fat } }
    var kcalProgress: Double { targets.kcal == 0 ? 0 : Double(eatenKcal) / Double(targets.kcal) }

    func entries(for meal: Meal) -> [FoodEntry] { foodEntries.filter { $0.meal == meal } }
    func kcal(for meal: Meal) -> Int { entries(for: meal).reduce(0) { $0 + $1.kcal } }

    func add(_ entry: FoodEntry) { foodEntries.append(entry) }

    // MARK: Lift workout (sample session for today's lift)

    func makeLowerBodyWorkout() -> [LiftExercise] {
        func sets(_ count: Int) -> [LiftSet] { (0..<count).map { _ in LiftSet() } }
        var squat = LiftExercise(name: "Barbell squat", targetSets: 3, targetReps: 8, sets: sets(3))
        squat.sets[0] = LiftSet(weight: "60", reps: "8", isDone: true)
        squat.sets[1] = LiftSet(weight: "60", reps: "8", isDone: true)
        return [
            squat,
            LiftExercise(name: "Romanian deadlift", targetSets: 3, targetReps: 10, sets: sets(3)),
            LiftExercise(name: "Walking lunge", targetSets: 3, targetReps: 12, sets: sets(3)),
            LiftExercise(name: "Leg press", targetSets: 3, targetReps: 12, sets: sets(3)),
            LiftExercise(name: "Calf raise", targetSets: 3, targetReps: 15, sets: sets(3)),
        ]
    }
}

// MARK: - Formatting helpers

enum Format {
    static func clock(_ seconds: Int) -> String {
        let seconds = max(0, seconds)
        let h = seconds / 3600, m = (seconds % 3600) / 60, s = seconds % 60
        return h > 0
            ? String(format: "%d:%02d:%02d", h, m, s)
            : String(format: "%02d:%02d", m, s)
    }

    static func number(_ value: Int) -> String {
        value.formatted(.number.grouping(.automatic))
    }
}
