import Foundation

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

    // Teaching thresholds only: neither a heat index nor a medical limit.
    init(score: Double) {
        self = score >= 65 ? .high : score >= 35 ? .elevated : .lower
    }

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
    var category: ExposureCategory { ExposureCategory(score: score) }
}
