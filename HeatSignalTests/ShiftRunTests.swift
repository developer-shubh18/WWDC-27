import Testing
@testable import HeatSignal

@MainActor
struct ShiftRunTests {
    private func rider() -> ShiftRun { ShiftRun(story: .rider, configuration: Story.rider.conditions) }

    /// Picks the choice of a kind, then continues past its outcome.
    private func play(_ run: ShiftRun, _ kinds: [ChoiceKind]) throws {
        for kind in kinds {
            let choice = try #require(run.situation.choices.first { $0.kind == kind })
            #expect(run.choose(choice))
            run.proceed()
        }
    }

    private func finishEmergency(_ run: ShiftRun) throws {
        for decision in run.story.emergency {
            let right = try #require(decision.choices.first { $0.isRight })
            #expect(run.answer(right))
            run.proceed()
        }
    }

    @Test func secondTapOnSameSituationIsIgnored() throws {
        let run = rider()
        let choices = run.situation.choices
        #expect(run.choose(choices[0]))
        #expect(!run.choose(choices[1]))
        #expect(!run.choose(choices[0]))
        #expect(run.events.count == 2)
        #expect(run.lastChoice == choices[0])
    }

    @Test func choicesFromAnotherSituationAreIgnored() {
        let run = rider()
        #expect(!run.choose(run.story.last.choices[0]))
        #expect(run.events.count == 1)
    }

    @Test func everyPathEndsWithFiveEvents() throws {
        func explore(_ story: Story, _ picks: [Int]) throws -> Int {
            let run = ShiftRun(story: story, configuration: story.conditions)
            for pick in picks {
                #expect(run.choose(run.situation.choices[pick]))
                run.proceed()
            }
            if run.phase == .coolingDown { run.proceed() }
            guard run.phase == .situation else {
                #expect(run.phase == .emergency(0))
                try finishEmergency(run)
                #expect(run.phase == .ending)
                #expect(run.events.map(\.minute) == [0, 150, 240, 300, 345])
                return 1
            }
            if run.category == .high && run.minute >= 240 {
                #expect(run.situation.choices.map(\.kind) == [.stop, .push], "\(story.scenario) \(picks)")
            }
            return try run.situation.choices.indices.reduce(0) { try $0 + explore(story, picks + [$1]) }
        }
        for story in StoryLibrary.allWritten { #expect(try explore(story, []) > 20) }
    }

    @Test func pushingTwiceShowsWarningSignsAtTwo() throws {
        let run = rider()
        try play(run, [.push, .push])
        #expect(run.minute == 240)
        #expect(run.category == .high)
        #expect(run.situation.choices.map(\.kind) == [.stop, .push])
        try play(run, [.stop])
        #expect(run.phase == .coolingDown)
        run.proceed()
        #expect(run.phase == .emergency(0))
        #expect(run.ending == .stopped)
        #expect(run.work == 6)
        #expect(run.events.count == 5)
        #expect(run.events[4].choiceID == nil)
    }

    @Test func highFirstReachedAtThreeStillOffersStop() throws {
        let run = rider()
        try play(run, [.breaks, .push, .water])
        #expect(run.minute == 300)
        #expect(run.situation.id == "warning-300")
        try play(run, [.stop])
        #expect(run.phase == .emergency(0))
        #expect(run.ending == .stopped)
    }

    @Test func carryingOnThenStoppingCountsAsStopped() throws {
        let run = rider()
        try play(run, [.push, .push, .push, .stop])
        #expect(run.ending == .stopped)
    }

    @Test func carryingOnTwiceCountsAsCarriedOn() throws {
        let run = rider()
        try play(run, [.push, .push, .push, .push])
        #expect(run.ending == .carriedOn)
        #expect(run.work == 9)
    }

    @Test func breaksAllDayFinishes() throws {
        let run = rider()
        try play(run, [.breaks, .breaks, .breaks, .breaks])
        #expect(run.ending == .finished)
        #expect(run.work == 5)
        #expect(run.events.allSatisfy { $0.category != .high })
    }

    @Test func skippingWorkIsNotTheSameAsStoppingForSigns() throws {
        let run = rider()
        try play(run, [.breaks, .stop, .breaks, .stop])
        #expect(run.ending == .finished)
    }

    @Test func wrongEmergencyAnswerExplainsAndStays() throws {
        let run = rider()
        try play(run, [.breaks, .breaks, .breaks, .breaks])
        let decision = run.story.emergency[0]
        let wrong = try #require(decision.choices.first { !$0.isRight })
        #expect(!run.answer(wrong))
        #expect(run.phase == .emergency(0))
        #expect(run.emergencyReply == wrong.reply)
        #expect(!run.emergencyAnswered)
        run.proceed()
        #expect(run.phase == .emergency(0))
        #expect(run.events.count == 5)
        let right = try #require(decision.choices.first { $0.isRight })
        #expect(run.answer(right))
        #expect(run.phase == .emergency(0))
        #expect(run.emergencyAnswered)
        run.proceed()
        #expect(run.phase == .emergency(1))
        #expect(run.emergencyReply == nil)
    }

    @Test func restartClearsEverything() throws {
        let run = rider()
        try play(run, [.push, .push, .push, .push])
        try finishEmergency(run)
        run.restart()
        #expect(run.phase == .situation)
        #expect(run.events.count == 1)
        #expect(run.work == 0)
        #expect(run.lastChoice == nil)
        #expect(run.ending == .finished)
    }
}
