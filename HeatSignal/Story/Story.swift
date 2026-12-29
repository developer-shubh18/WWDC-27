import Foundation

/// What a choice means for the model. The player never sees these names.
nonisolated enum ChoiceKind: String, Codable, CaseIterable {
    /// Keep working through it.
    case push
    /// Drink and carry on.
    case water
    /// Keep working, with rest, shade, help or a gentler pace.
    case breaks
    /// Give up that piece of work.
    case stop
}

nonisolated struct Choice: Identifiable, Equatable {
    let id: String
    let title: String
    let kind: ChoiceKind
    /// Orders, sales or loads finished by choosing this.
    let work: Int
    let outcome: String
    let why: HealthLine
}

nonisolated struct Situation: Identifiable, Equatable {
    let id: String
    let minute: Int
    let text: String
    let choices: [Choice]
}

/// What the player counts during the day.
nonisolated enum WorkUnit {
    case orders, sales, loads

    func noun(_ number: Int) -> String {
        switch self {
        case .orders: number == 1 ? String(localized: "order") : String(localized: "orders")
        case .sales: number == 1 ? String(localized: "sale") : String(localized: "sales")
        case .loads: number == 1 ? String(localized: "load") : String(localized: "loads")
        }
    }

    func count(_ number: Int) -> String { "\(number) \(noun(number))" }
}

nonisolated struct EmergencyChoice: Identifiable, Equatable {
    let id: String
    let title: String
    let isRight: Bool
    let reply: HealthLine
}

nonisolated struct EmergencyDecision: Equatable {
    let question: String
    let choices: [EmergencyChoice]
}

/// One job's day, from 10:00 to 3:45.
nonisolated struct Story {
    let scenario: WorkScenario
    /// Raise this when choices, work or times change, so old shifts are not compared with a new day.
    let version: Int
    let intro: String
    let coworker: String
    let unit: WorkUnit
    let conditions: ScenarioConfiguration
    let opening: Situation
    let peak: Situation
    let checkLower: Situation
    let checkElevated: Situation
    let last: Situation
    let emergencyOpening: String

    var emergency: [EmergencyDecision] { SharedScenes.emergency }

    /// Anyone at High from 2:00 on has warning signs, and is only offered stopping or carrying on.
    func situation(at minute: Int, category: ExposureCategory) -> Situation {
        switch minute {
        case ..<150: opening
        case ..<240: peak
        case ..<300:
            switch category {
            case .lower: checkLower
            case .elevated: checkElevated
            case .high: SharedScenes.warningSigns(minute: 240, coworker: coworker, work: pushWork(in: checkElevated))
            }
        default:
            category == .high
                ? SharedScenes.warningSigns(minute: 300, coworker: coworker, work: pushWork(in: last))
                : last
        }
    }

    private func pushWork(in situation: Situation) -> Int {
        situation.choices.first { $0.kind == .push }?.work ?? 0
    }
}

nonisolated enum StoryLibrary {
    static var allWritten: [Story] { WorkScenario.allCases.map(story(for:)) }

    static func story(for scenario: WorkScenario) -> Story {
        switch scenario {
        case .delivery: .rider
        case .vending: .vendor
        case .outdoor: .outdoor
        }
    }
}
