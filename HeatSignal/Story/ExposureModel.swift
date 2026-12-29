import Foundation

/// The times a day is recorded at, in minutes after 10:00.
nonisolated enum StoryClock {
    static let minutes = [0, 150, 240, 300, 345]

    static func temperature(peak: Double, minute: Int) -> Double {
        switch minute {
        case ..<150: peak - 8
        case ..<345: peak
        default: peak - 1
        }
    }

    /// A fixed day, so clock times never shift with daylight saving.
    static func time(minute: Int) -> Date {
        let components = DateComponents(year: 2027, month: 1, day: 15, hour: 10, minute: minute)
        return Calendar.current.date(from: components) ?? .now
    }
}

/// Teaching weights only: neither a heat index nor a validated physiological model.
nonisolated enum ExposureModel {
    static func start(_ conditions: ScenarioConfiguration) -> Double {
        clamp(10 + 0.3 * load(at: StoryClock.temperature(peak: conditions.temperatureCelsius, minute: 0), conditions))
    }

    static func next(_ exposure: Double, kind: ChoiceKind, from: Int, to: Int,
                     conditions: ScenarioConfiguration) -> Double {
        let peak = conditions.temperatureCelsius
        let average = (StoryClock.temperature(peak: peak, minute: from) + StoryClock.temperature(peak: peak, minute: to)) / 2
        let load = load(at: average, conditions)
        switch kind {
        case .push: return clamp(exposure + 18 + 0.7 * load)
        case .water: return clamp(exposure + 8 + 0.65 * load)
        case .breaks: return clamp(0.65 * exposure + 4 + 0.6 * load)
        case .stop: return clamp(0.5 * exposure + 0.25 * load)
        }
    }

    private static func load(at temperature: Double, _ conditions: ScenarioConfiguration) -> Double {
        let value = (temperature - 24) * 0.7
            + (conditions.humidityPercentage - 20) * 0.08
            + max(0, temperature - 40) * 1.5
            + Double(conditions.activity.rawValue) * 3
            + (conditions.directSun ? 4 : 0)
            + (conditions.protectiveClothing ? 4 : 0)
        return max(0, value)
    }

    private static func clamp(_ value: Double) -> Double { min(100, max(0, value)) }
}
