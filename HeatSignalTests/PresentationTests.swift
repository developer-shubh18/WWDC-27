import Foundation
import Testing
@testable import HeatSignal

struct PresentationTests {
    @Test func temperaturesConvert() {
        #expect(TemperatureText.string(celsius: 38, fahrenheit: false) == "38\u{00A0}°C")
        #expect(TemperatureText.string(celsius: 38, fahrenheit: true) == "100\u{00A0}°F")
        #expect(TemperatureText.string(celsius: 30, fahrenheit: true) == "86\u{00A0}°F")
    }

    @Test func costWordingIsHonest() {
        #expect(EndingCopy.cost(.withBreaks, difference: 4, unit: .orders) == "The breaks would have cost 4 orders.")
        #expect(EndingCopy.cost(.withBreaks, difference: 1, unit: .orders) == "The breaks would have cost 1 order.")
        #expect(EndingCopy.cost(.withBreaks, difference: 0, unit: .loads) == "The breaks would have cost nothing.")
        #expect(EndingCopy.cost(.withBreaks, difference: -1, unit: .sales) == "The breaks would have gained 1 sale.")
        #expect(EndingCopy.cost(.withoutBreaks, difference: -4, unit: .orders) == "Your careful choices cost 4 orders.")
        #expect(EndingCopy.cost(.withoutBreaks, difference: 0, unit: .orders) == "Your careful choices cost nothing.")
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
        #expect(summary == "Your day peaked at High exposure. With breaks, it peaked at Elevated exposure.")
        #expect(EndingCopy.chartSummary(events: run.events, comparison: nil) == "Your day peaked at High exposure.")
    }

    @Test func workCountsReadNaturally() {
        #expect(WorkUnit.orders.count(1) == "1 order")
        #expect(WorkUnit.orders.count(9) == "9 orders")
        #expect(WorkUnit.sales.count(0) == "0 sales")
        #expect(WorkUnit.loads.count(1) == "1 load")
    }

    @Test func carriedOnMessageNamesTheSigns() {
        let copy = EndingCopy.message(ending: .carriedOn, highAt: 240)
        #expect(copy.contains("signs of heat exhaustion"))
        #expect(copy.contains("medical"))
        #expect(!EndingCopy.message(ending: .finished, highAt: nil).contains("signs"))
    }

    @MainActor @Test func finishedMessageSaysWhenExposureWasHigh() throws {
        let run = ShiftRun(story: .rider, configuration: Story.rider.conditions)
        for kind in [ChoiceKind.breaks, .push, .breaks, .push] {
            let choice = try #require(run.situation.choices.first { $0.kind == kind })
            #expect(run.choose(choice))
            run.proceed()
        }
        #expect(run.ending == .finished)
        #expect(run.firstHighMinute == 345)
        let time = StoryClock.time(minute: 345).formatted(date: .omitted, time: .shortened)
        #expect(EndingCopy.message(ending: .finished, highAt: run.firstHighMinute) == "Your exposure reached High at \(time).")
    }

    @Test func signsCardNamesEveryEmergencySign() {
        for sign in ["Confusion", "slurred speech", "collapse"] { #expect(EndingCopy.signs.contains(sign), "\(sign)") }
        #expect(words(EndingCopy.signs) <= 25)
    }

    /// Someone listening has to hear everything that explains what happens next.
    @MainActor @Test func spokenGuidanceSaysWhatTheScreenSays() throws {
        let run = ShiftRun(story: .rider, configuration: Story.rider.conditions)
        #expect(run.spokenText.hasPrefix(run.situation.text))
        for id in ["rider-start-ride", "rider-peak-all", "warning-240-stop"] {
            let choice = try #require(run.situation.choices.first { $0.id == id })
            #expect(run.choose(choice))
            #expect(run.spokenText.contains(choice.outcome) && run.spokenText.contains(choice.why.text))
            #expect(run.spokenText.contains(run.category.title))
            run.proceed()
        }
        #expect(run.phase == .coolingDown)
        run.proceed()
        #expect(run.emergencyOpening.hasPrefix("A few days later. "))
        #expect(run.spokenText.hasPrefix(run.emergencyOpening))
        for decision in run.story.emergency {
            #expect(run.spokenText.contains(decision.question))
            #expect(run.answer(try #require(decision.choices.first { $0.isRight })))
            run.proceed()
        }
        #expect(run.spokenText.contains("6 orders"))
        #expect(run.spokenText.contains(EndingCopy.title(ending: .stopped)))
    }

    @MainActor @Test func onlySomeoneWhoStoppedReadsAFewDaysLater() throws {
        let run = ShiftRun(story: .rider, configuration: Story.rider.conditions)
        #expect(run.emergencyOpening == Story.rider.emergencyOpening)
    }

    // MARK: Three minutes of reading

    /// Words with at least one letter or digit, so "/" and "·" do not count.
    private func words(_ text: String) -> Int {
        text.split(whereSeparator: \.isWhitespace).filter { $0.contains { $0.isLetter || $0.isNumber } }.count
    }

    private func words(_ texts: [String]) -> Int { texts.map { words($0) }.reduce(0, +) }

    /// One situation, its longest outcome, and the status line above each.
    private func longest(_ situations: [Situation], unit: WorkUnit) -> Int {
        situations.map { situation in
            let status = words([ExposureCategory.elevated.title, unit.count(9)])
            let card = words([situation.text] + situation.choices.map(\.title))
            let outcome = situation.choices.map {
                words([$0.outcome, "+" + unit.count($0.work), $0.why.text, $0.why.source.agency])
            }.max() ?? 0
            return card + outcome + status * 2 + words("10:00 AM · 30 °C")
        }.max() ?? 0
    }

    /// Every word on the longest route. Text that comes back unchanged, such as
    /// "Continue", counts the first time.
    private func routeWords(_ story: Story) -> Int {
        let unit = story.unit
        var total = words([ScreenCopy.landing, "Explore a workday", "Learn the warning signs", ScreenCopy.jobList])
        total += words([story.intro, "Up to 38 °C", "50% humidity", "10:00 AM to 3:45 PM", "Start the shift", "Adjust conditions"])
        total += words(["Illustrative exposure", "Continue", "Close"])
        total += longest([story.opening], unit: unit) + longest([story.peak], unit: unit)
        total += longest([story.checkLower, story.checkElevated, story.situation(at: 240, category: .high)], unit: unit)
        total += longest([story.last, story.situation(at: 300, category: .high)], unit: unit)
        total += words(["3:45 PM · 37 °C", ScreenCopy.emergencyNotice, "Emergency", story.emergencyOpening])
        for decision in story.emergency {
            total += words([decision.question] + decision.choices.map(\.title))
            total += words(decision.choices.filter(\.isRight).flatMap { [$0.reply.text, $0.reply.source.agency] })
        }
        let messages = [ShiftEnding.finished, .stopped, .carriedOn].map {
            words([EndingCopy.title(ending: $0), EndingCopy.message(ending: $0, highAt: 345)])
        }
        total += messages.max() ?? 0
        let high = [SimulationEvent(minute: 0, score: 80, title: "", explanation: "")]
        let other = DayComparison(story: story, configuration: story.conditions, events: high)
        total += words([unit.count(9), "Two versions of one day", "High", "10 AM 12 PM 2 PM", "Your day", "With breaks"])
        total += words([EndingCopy.chartSummary(events: high, comparison: other), EndingCopy.cost(.withBreaks, difference: 4, unit: unit)])
        total += words(["Signs to notice", EndingCopy.signs, "Saved to Progress", "Try the day again", "Try another job"])
        return total
    }

    @Test func routeStaysWithinWordBudget() {
        for story in StoryLibrary.allWritten {
            let total = routeWords(story)
            #expect(total <= 550, "\(story.scenario) reads \(total) words")
            #expect(total > 400)
        }
    }
}
