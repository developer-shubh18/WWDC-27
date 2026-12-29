import Foundation
import Observation

nonisolated enum WorkScenario: String, Codable, CaseIterable, Identifiable {
    case delivery, vending, outdoor
    var id: Self { self }
    var title: String {
        switch self {
        case .delivery: String(localized: "Delivery rider")
        case .vending: String(localized: "Street vendor")
        case .outdoor: String(localized: "Outdoor shift")
        }
    }
    var symbol: String {
        switch self {
        case .delivery: "bicycle"
        case .vending: "storefront"
        case .outdoor: "shippingbox"
        }
    }
    var detail: String {
        switch self {
        case .delivery: String(localized: "Busy streets. Back-to-back deliveries.")
        case .vending: String(localized: "A long afternoon at your stall.")
        case .outdoor: String(localized: "Hands-on work under the sun.")
        }
    }
}

nonisolated enum ActivityLevel: Int, Codable, CaseIterable, Identifiable {
    case light, moderate, strenuous
    var id: Self { self }
    var title: String {
        switch self {
        case .light: String(localized: "Light")
        case .moderate: String(localized: "Moderate")
        case .strenuous: String(localized: "Strenuous")
        }
    }
}

nonisolated struct ScenarioConfiguration: Codable {
    var scenario: WorkScenario = .delivery
    var temperatureCelsius = 32.0
    var humidityPercentage = 60.0
    var activity: ActivityLevel = .moderate
    var directSun = true
    var protectiveClothing = false
    var durationMinutes = 120

    var isValid: Bool {
        temperatureCelsius.isFinite && humidityPercentage.isFinite
        && (20...45).contains(temperatureCelsius)
        && (10...100).contains(humidityPercentage)
        && [60, 120, 180, 345].contains(durationMinutes)
    }
}

nonisolated enum ExposureCategory: Int {
    case lower, elevated, high
    var title: String {
        switch self {
        case .lower: String(localized: "Lower exposure")
        case .elevated: String(localized: "Elevated exposure")
        case .high: String(localized: "High exposure")
        }
    }
    var symbol: String {
        switch self {
        case .lower: "leaf"
        case .elevated: "sun.max"
        case .high: "exclamationmark.triangle"
        }
    }
}

nonisolated enum WorkDecision: String, CaseIterable, Identifiable {
    case work, shade, water, cool, intensity
    var id: Self { self }
    var title: String {
        switch self {
        case .work: String(localized: "Continue working")
        case .shade: String(localized: "Rest in shade")
        case .water: String(localized: "Pause for water")
        case .cool: String(localized: "Move somewhere cooler")
        case .intensity: String(localized: "Increase activity")
        }
    }
    var symbol: String {
        switch self {
        case .work: "arrow.right"
        case .shade: "tree"
        case .water: "drop"
        case .cool: "snowflake"
        case .intensity: "figure.run"
        }
    }
    var explanation: String {
        switch self {
        case .work: String(localized: "More time working adds exposure in this illustrative model.")
        case .shade: String(localized: "A recovery break removes direct sun and reduces accumulated exposure in this scenario.")
        case .water: String(localized: "Water is one part of prevention. This pause does not cancel heat exposure or replace cooling and rest.")
        case .cool: String(localized: "A cooler setting and rest reduce the simulated exposure.")
        case .intensity: String(localized: "More demanding work adds to the scenario’s exposure.")
        }
    }
}

nonisolated struct SimulationEvent: Identifiable {
    // Minutes are unique within a run and remain stable when history is reloaded.
    var id: Int { minute }
    let minute: Int
    let score: Double
    let title: String
    let explanation: String
    /// Set for story shifts only; older shifts have neither.
    var choiceID: String? = nil
    var work: Int? = nil
    var category: ExposureCategory { HeatRiskEngine.category(for: score) }
}

nonisolated enum HeatRiskEngine {
    // Teaching weights only: neither a heat index nor a validated physiological model.
    static func initialScore(for configuration: ScenarioConfiguration) -> Double? {
        guard configuration.isValid else { return nil }
        let value = (configuration.temperatureCelsius - 20) * 1.5
            + (configuration.humidityPercentage - 10) * 0.2
            + Double(configuration.activity.rawValue) * 10
            + (configuration.directSun ? 10 : 0)
            + (configuration.protectiveClothing ? 8 : 0)
        return min(100, max(0, value))
    }

    static func category(for score: Double) -> ExposureCategory {
        if score >= 65 { return .high }
        if score >= 35 { return .elevated }
        return .lower
    }

    static func nextScore(_ score: Double, decision: WorkDecision, activity: ActivityLevel) -> Double {
        let change: Double
        switch decision {
        case .work: change = 7 + Double(activity.rawValue) * 3
        case .shade: change = -12
        case .water: change = 0
        case .cool: change = -20
        case .intensity: change = 16
        }
        return min(100, max(0, score + change))
    }
}

@MainActor @Observable
final class SimulationViewModel {
    private(set) var configuration: ScenarioConfiguration
    private(set) var events: [SimulationEvent] = []
    private(set) var isComplete = false
    var elapsedMinutes: Int { events.last?.minute ?? 0 }
    var score: Double { events.last?.score ?? 0 }
    var category: ExposureCategory { HeatRiskEngine.category(for: score) }

    init(configuration: ScenarioConfiguration) {
        self.configuration = configuration
        restart()
    }

    func decide(_ decision: WorkDecision) {
        guard !isComplete, !events.isEmpty else { return }
        let minute = min(configuration.durationMinutes, elapsedMinutes + 30)
        let next = HeatRiskEngine.nextScore(score, decision: decision, activity: configuration.activity)
        events.append(SimulationEvent(minute: minute, score: next,
                                      title: decision.title, explanation: decision.explanation))
        isComplete = minute >= configuration.durationMinutes
    }

    func restart() {
        isComplete = false
        guard let initial = HeatRiskEngine.initialScore(for: configuration) else {
            events = []
            return
        }
        events = [SimulationEvent(minute: 0, score: initial, title: String(localized: "Shift begins"),
                                  explanation: String(localized: "Temperature, humidity, activity, sun and clothing set the opening scenario."))]
    }
}
