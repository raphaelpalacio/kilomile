import SwiftUI
import Observation

// MARK: - Onboarding answers

enum TrainingGoal: String, CaseIterable, Identifiable {
    case balanced, race, strength, active

    var id: String { rawValue }

    var title: String {
        switch self {
        case .balanced: "Build balanced fitness"
        case .race: "Run a stronger race"
        case .strength: "Get stronger"
        case .active: "Feel good, stay active"
        }
    }

    var subtitle: String {
        switch self {
        case .balanced: "Get stronger and run consistently"
        case .race: "Build endurance without losing strength"
        case .strength: "Prioritize the gym and keep running"
        case .active: "Make movement part of your routine"
        }
    }
}

enum HeightUnit: String, CaseIterable, Identifiable {
    case cm, `in`
    var id: String { rawValue }
    var label: String { rawValue }
    var perCentimetre: Double { self == .cm ? 1 : 1 / 2.54 }
}

enum WeightUnit: String, CaseIterable, Identifiable {
    case kg, lb
    var id: String { rawValue }
    var label: String { rawValue }
    var perKilogram: Double { self == .kg ? 1 : 2.20462 }
}

enum ConnectedService: String, CaseIterable, Identifiable {
    case appleHealth, strava, garmin

    var id: String { rawValue }

    var name: String {
        switch self {
        case .appleHealth: "Apple Health"
        case .strava: "Strava"
        case .garmin: "Garmin"
        }
    }

    var detail: String {
        switch self {
        case .appleHealth: "Activity, workouts and health"
        case .strava: "Runs and activities"
        case .garmin: "Training and recovery"
        }
    }

    /// Single-glyph badge shown in the Figma design.
    var badgeSymbol: String? { self == .appleHealth ? "heart.fill" : nil }
    var badgeLetter: String { self == .strava ? "S" : "G" }
}

@MainActor
@Observable
final class AppModel {
    // Age gate
    var isAdult: Bool? = true

    // Goal
    var goal: TrainingGoal = .balanced

    // Schedule
    var trainingDays = 4

    // Body stats
    var heightText = "170"
    var heightUnit: HeightUnit = .cm
    var weightText = "68"
    var weightUnit: WeightUnit = .kg
    var birthDate: Date?

    // Health check
    var isPregnant = false
    var hasMedicalCondition = false

    // Connections
    var connected: Set<ConnectedService> = []

    // Display preferences
    var hideCalories = false

    /// A "yes" to either health question switches the app to training-only mode (no calorie deficit shown).
    var trainingOnlyMode: Bool { isPregnant || hasMedicalCondition }

    var plannedRuns: Int { (trainingDays + 1) / 2 }
    var plannedLifts: Int { trainingDays - plannedRuns }
    var restDays: Int { 7 - trainingDays }

    func toggle(_ service: ConnectedService) {
        if connected.contains(service) {
            connected.remove(service)
        } else {
            connected.insert(service)
        }
    }

    func convertHeight(to unit: HeightUnit) {
        guard unit != heightUnit, let value = Double(heightText) else { heightUnit = unit; return }
        let cm = value / heightUnit.perCentimetre
        heightText = String(Int((cm * unit.perCentimetre).rounded()))
        heightUnit = unit
    }

    func convertWeight(to unit: WeightUnit) {
        guard unit != weightUnit, let value = Double(weightText) else { weightUnit = unit; return }
        let kg = value / weightUnit.perKilogram
        weightText = String(Int((kg * unit.perKilogram).rounded()))
        weightUnit = unit
    }
}
