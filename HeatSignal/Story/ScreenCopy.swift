import Foundation

/// Text every player passes on the way to an ending, kept together so a test
/// can hold the whole route to three minutes of reading.
nonisolated enum ScreenCopy {
    static var landingTitle: String { String(localized: "One shift.\nReal choices.") }
    static var landingText: String { String(localized: "Live a hot working day, and practice the decisions that keep people safe.") }
    static var privacy: String { String(localized: "Offline. Private. No account needed.") }
    static var note: String {
        String(localized: "Practice, not prediction. These scenarios do not measure your body or assess whether real work is safe.")
    }
    static var chooseTitle: String { String(localized: "Choose your workday") }
    static var emergencyNotice: String { String(localized: "If this is happening now, call your local emergency number.") }

    static var landing: String { [landingTitle, landingText, privacy, note].joined(separator: " ") }
    static var jobList: String {
        ([chooseTitle] + WorkScenario.allCases.map { $0.title + " " + $0.detail }).joined(separator: " ")
    }
}

nonisolated enum TemperatureText {
    static func string(celsius: Double, fahrenheit: Bool) -> String {
        let value = fahrenheit ? celsius * 9 / 5 + 32 : celsius
        // A non-breaking space keeps the number and its unit on one line.
        return value.formatted(.number.precision(.fractionLength(0))) + "\u{00A0}" + (fahrenheit ? "°F" : "°C")
    }
}

nonisolated enum EndingCopy {
    static func title(ending: ShiftEnding) -> String {
        switch ending {
        case .finished: String(localized: "The day is done.")
        case .stopped: String(localized: "You stopped when it mattered.")
        case .carriedOn: String(localized: "You worked through the warning signs.")
        }
    }

    static func message(ending: ShiftEnding, reachedHigh: Bool) -> String {
        switch ending {
        case .finished:
            reachedHigh
                ? String(localized: "Your exposure reached High before the day was over.")
                : String(localized: "Your exposure stayed below High all day.")
        case .stopped:
            String(localized: "Stopping cost you real work. With signs of heat exhaustion, it is still the right call.")
        case .carriedOn:
            String(localized: "Those were signs of heat exhaustion. In real life, that is the moment to stop and get medical care.")
        }
    }

    /// `difference` is the player's work minus the other day's.
    static func cost(_ kind: DayComparison.Kind, difference: Int, unit: WorkUnit) -> String {
        let amount = abs(difference)
        let noun = unit.noun(amount)
        switch (kind, difference) {
        case (.withBreaks, 0): return String(localized: "A day with breaks would have finished just as much.")
        case (.withBreaks, 1...): return String(localized: "A day with breaks would have finished \(amount) fewer \(noun).")
        case (.withBreaks, _): return String(localized: "A day with breaks would have finished \(amount) more \(noun).")
        case (.withoutBreaks, 0): return String(localized: "A day without breaks would have finished just as much.")
        case (.withoutBreaks, 1...): return String(localized: "A day without breaks would have finished \(amount) fewer \(noun).")
        case (.withoutBreaks, _): return String(localized: "A day without breaks would have finished \(amount) more \(noun).")
        }
    }

    /// Peaks, not endings: a shift stopped with warning signs cools down before it ends.
    static func chartSummary(events: [SimulationEvent], comparison: DayComparison?) -> String {
        let peak = peakTitle(events)
        guard let comparison else {
            return String(localized: "Your day peaked at \(peak). Illustrative, not a clinical measurement.")
        }
        let other = peakTitle(comparison.points)
        return comparison.kind == .withBreaks
            ? String(localized: "Your day peaked at \(peak). With breaks, it peaked at \(other). Illustrative, not a clinical measurement.")
            : String(localized: "Your day peaked at \(peak). Without breaks, it peaked at \(other). Illustrative, not a clinical measurement.")
    }

    private static func peakTitle(_ events: [SimulationEvent]) -> String {
        events.max { $0.score < $1.score }?.category.title ?? ""
    }

    static var signs: String {
        String(localized: "Headache, nausea, dizziness, weakness, heavy sweating: stop, cool down and get medical care. Confusion or slurred speech: call for emergency help.")
    }
}
