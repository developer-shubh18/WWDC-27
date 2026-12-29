import Foundation

/// The same day lived differently, replayed through the same model as the player's.
nonisolated struct DayComparison {
    enum Kind { case withBreaks, withoutBreaks }

    let kind: Kind
    let points: [SimulationEvent]
    let work: Int
    /// The player's work minus this day's. Positive means breaks would have cost something.
    let workDifference: Int

    init(story: Story, configuration: ScenarioConfiguration, events: [SimulationEvent]) {
        let careful = Self.replay(story, configuration, choosing: .breaks)
        // A day that already looks like the careful one learns more from the other extreme.
        let isCareful = abs(Self.average(events) - Self.average(careful)) <= 5
        kind = isCareful ? .withoutBreaks : .withBreaks
        points = isCareful ? Self.replay(story, configuration, choosing: .push) : careful
        work = Self.work(points)
        workDifference = Self.work(events) - work
    }

    private static func replay(_ story: Story, _ configuration: ScenarioConfiguration,
                               choosing kind: ChoiceKind) -> [SimulationEvent] {
        var events = [SimulationEvent(minute: 0, score: ExposureModel.start(configuration), title: "", explanation: "")]
        var stopped = false
        for (from, to) in zip(StoryClock.minutes, StoryClock.minutes.dropFirst()) {
            let score = events[events.count - 1].score
            let situation = story.situation(at: from, category: HeatRiskEngine.category(for: score))
            // Warning signs offer no short break, so a careful day stops there.
            let choice = situation.choices.first { $0.kind == kind } ?? situation.choices.first { $0.kind == .stop }
            let used = stopped ? .stop : choice?.kind ?? .stop
            events.append(SimulationEvent(minute: to,
                                          score: ExposureModel.next(score, kind: used, from: from, to: to, conditions: configuration),
                                          title: "", explanation: "", work: stopped ? 0 : choice?.work ?? 0))
            if used == .stop && kind == .breaks { stopped = true }
        }
        return events
    }

    private static func average(_ events: [SimulationEvent]) -> Double {
        events.isEmpty ? 0 : events.map(\.score).reduce(0, +) / Double(events.count)
    }

    private static func work(_ events: [SimulationEvent]) -> Int {
        events.compactMap(\.work).reduce(0, +)
    }
}
