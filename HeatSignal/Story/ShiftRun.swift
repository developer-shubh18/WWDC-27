import Foundation
import Observation

nonisolated enum ShiftEnding: String, Codable {
    /// Never worked on with warning signs.
    case finished
    /// Stopped to get checked.
    case stopped
    /// Worked on with warning signs, and never stopped.
    case carriedOn
}

/// One playthrough of a day. Views only present this state.
@MainActor @Observable
final class ShiftRun {
    enum Phase: Equatable {
        case situation, outcome, coolingDown, emergency(Int), ending
    }

    let story: Story
    let configuration: ScenarioConfiguration
    private(set) var phase = Phase.situation
    private(set) var events: [SimulationEvent] = []
    private(set) var lastChoice: Choice?
    /// The reply to the latest emergency answer, right or wrong.
    private(set) var emergencyReply: HealthLine?
    private(set) var emergencyAnswered = false
    private(set) var ending = ShiftEnding.finished

    var minute: Int { events.last?.minute ?? 0 }
    var exposure: Double { events.last?.score ?? 0 }
    var category: ExposureCategory { ExposureCategory(score: exposure) }
    var work: Int { events.compactMap(\.work).reduce(0, +) }
    var firstHighMinute: Int? { events.first { $0.category == .high }?.minute }
    /// Someone who stopped for care is never pulled out of it to help.
    var emergencyOpening: String {
        ending == .stopped ? String(localized: "A few days later. \(story.emergencyOpening)") : story.emergencyOpening
    }
    /// The situation on screen. During an outcome it is the one just answered.
    private(set) var situation: Situation

    init(story: Story, configuration: ScenarioConfiguration) {
        self.story = story
        self.configuration = configuration
        situation = story.opening
        restart()
    }

    @discardableResult
    func choose(_ choice: Choice) -> Bool {
        guard phase == .situation, situation.choices.contains(choice) else { return false }
        if category == .high && minute >= 240 {
            if choice.kind == .stop { ending = .stopped } else { ending = .carriedOn }
        }
        lastChoice = choice
        record(kind: choice.kind, work: choice.work, choiceID: choice.id, title: choice.title,
               explanation: choice.outcome + " " + choice.why.text)
        phase = .outcome
        return true
    }

    /// Continue after an outcome, the cooling-down pause or a right emergency answer.
    func proceed() {
        switch phase {
        case .outcome where ending == .stopped && minute == 300:
            record(kind: .stop, work: 0, choiceID: nil, title: String(localized: "Cooling down"),
                   explanation: String(localized: "You rest somewhere cool, and someone stays with you."))
            phase = .coolingDown
        case .outcome where minute == StoryClock.minutes.last, .coolingDown:
            phase = .emergency(0)
        case .outcome:
            situation = story.situation(at: minute, category: category)
            phase = .situation
        case .emergency(let step) where emergencyAnswered:
            emergencyReply = nil
            emergencyAnswered = false
            phase = step + 1 < story.emergency.count ? .emergency(step + 1) : .ending
        case .situation, .emergency, .ending:
            break
        }
    }

    /// A wrong answer explains why and leaves the question open. Nothing is scored.
    @discardableResult
    func answer(_ choice: EmergencyChoice) -> Bool {
        guard case .emergency(let step) = phase, !emergencyAnswered,
              story.emergency[step].choices.contains(choice) else { return false }
        emergencyReply = choice.reply
        emergencyAnswered = choice.isRight
        return choice.isRight
    }

    func restart() {
        phase = .situation
        situation = story.opening
        lastChoice = nil
        emergencyReply = nil
        emergencyAnswered = false
        ending = .finished
        events = [SimulationEvent(minute: 0, score: ExposureModel.start(configuration),
                                  title: String(localized: "Shift begins"), explanation: story.intro)]
    }

    private func record(kind: ChoiceKind, work: Int, choiceID: String?, title: String, explanation: String) {
        guard let next = StoryClock.minutes.first(where: { $0 > minute }) else { return }
        let score = ExposureModel.next(exposure, kind: kind, from: minute, to: next, conditions: configuration)
        events.append(SimulationEvent(minute: next, score: score, title: title, explanation: explanation,
                                      choiceID: choiceID, work: work))
    }
}
