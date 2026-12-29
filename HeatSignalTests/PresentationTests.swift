import Testing
@testable import HeatSignal

struct PresentationTests {
    private func words(_ text: String) -> Int { text.split(whereSeparator: \.isWhitespace).count }

    @Test func temperaturesConvert() {
        #expect(TemperatureText.string(celsius: 38, fahrenheit: false) == "38\u{00A0}°C")
        #expect(TemperatureText.string(celsius: 38, fahrenheit: true) == "100\u{00A0}°F")
        #expect(TemperatureText.string(celsius: 30, fahrenheit: true) == "86\u{00A0}°F")
    }

    @Test func costWordingIsHonest() {
        #expect(EndingCopy.cost(.withBreaks, difference: 4, unit: .orders) == "A day with breaks would have finished 4 fewer orders.")
        #expect(EndingCopy.cost(.withBreaks, difference: 1, unit: .orders) == "A day with breaks would have finished 1 fewer order.")
        #expect(EndingCopy.cost(.withBreaks, difference: 0, unit: .loads) == "A day with breaks would have finished just as much.")
        #expect(EndingCopy.cost(.withBreaks, difference: -1, unit: .sales) == "A day with breaks would have finished 1 more sale.")
        #expect(EndingCopy.cost(.withoutBreaks, difference: -4, unit: .orders) == "A day without breaks would have finished 4 more orders.")
    }

    /// Stopping cools the player down, so comparing how the days ended would make breaks look worse.
    @MainActor @Test func chartSummaryComparesThePeaks() throws {
        let run = ShiftRun(story: .rider, configuration: Story.rider.conditions)
        for id in ["rider-start-ride", "rider-peak-all", "warning-240-stop"] {
            let choice = try #require(run.situation.choices.first { $0.id == id })
            #expect(run.choose(choice))
            run.proceed()
        }
        let comparison = DayComparison(story: run.story, configuration: run.configuration, events: run.events)
        let summary = EndingCopy.chartSummary(events: run.events, comparison: comparison)
        #expect(summary.hasPrefix("Your day peaked at High exposure. With breaks, it peaked at Elevated exposure."))
        #expect(EndingCopy.chartSummary(events: run.events, comparison: nil).hasPrefix("Your day peaked at High exposure. Illustrative"))
    }

    @Test func workCountsReadNaturally() {
        #expect(WorkUnit.orders.count(1) == "1 order")
        #expect(WorkUnit.orders.count(9) == "9 orders")
        #expect(WorkUnit.sales.count(0) == "0 sales")
        #expect(WorkUnit.loads.count(1) == "1 load")
    }

    @Test func carriedOnMessageNamesTheSigns() {
        let copy = EndingCopy.message(ending: .carriedOn, reachedHigh: true)
        #expect(copy.contains("signs of heat exhaustion"))
        #expect(copy.contains("medical"))
        #expect(!EndingCopy.message(ending: .finished, reachedHigh: false).contains("signs"))
        #expect(EndingCopy.message(ending: .finished, reachedHigh: true).contains("High"))
    }

    /// Everything read at one situation, with its longest outcome.
    private func longest(_ situations: [Situation]) -> Int {
        var most = 0
        for situation in situations {
            var count = words(situation.text)
            var outcome = 0
            for choice in situation.choices {
                count += words(choice.title)
                outcome = max(outcome, words(choice.outcome) + words(choice.why.text))
            }
            most = max(most, count + outcome)
        }
        return most
    }

    private func routeWords(_ story: Story) -> Int {
        var total = longest([story.opening]) + longest([story.peak])
        total += longest([story.checkLower, story.checkElevated, story.situation(at: 240, category: .high)])
        total += longest([story.last, story.situation(at: 300, category: .high)])
        total += words(story.intro) + words(story.emergencyOpening)
        for decision in story.emergency {
            total += words(decision.question)
            for choice in decision.choices {
                total += words(choice.title)
                if choice.isRight { total += words(choice.reply.text) }
            }
        }
        var ending = 0
        for kind in [ShiftEnding.finished, .stopped, .carriedOn] {
            ending = max(ending, words(EndingCopy.title(ending: kind)) + words(EndingCopy.message(ending: kind, reachedHigh: true)))
        }
        total += ending + words(EndingCopy.signs)
        total += words(EndingCopy.cost(.withBreaks, difference: 4, unit: story.unit))
        total += words(ScreenCopy.landing) + words(ScreenCopy.jobList) + words(ScreenCopy.emergencyNotice)
        return total
    }

    @Test func routeStaysWithinWordBudget() {
        for story in StoryLibrary.allWritten {
            let total = routeWords(story)
            #expect(total <= 550, "\(story.scenario) reads \(total) words")
            #expect(total > 300)
        }
    }
}
