import Testing
@testable import HeatSignal

@MainActor
struct DayComparisonTests {
    private func compare(_ kinds: [ChoiceKind], in story: Story = .rider) throws -> DayComparison {
        let run = ShiftRun(story: story, configuration: story.conditions)
        for kind in kinds {
            let choice = try #require(run.situation.choices.first { $0.kind == kind })
            #expect(run.choose(choice))
            run.proceed()
        }
        if run.phase == .coolingDown { run.proceed() }
        return DayComparison(story: run.story, configuration: run.configuration, events: run.events)
    }

    @Test func pushedDayComparesWithBreaks() throws {
        let day = try compare([.push, .push, .push, .push])
        #expect(day.kind == .withBreaks)
        #expect(day.work == 5)
        #expect(day.workDifference == 4)
        #expect(day.points.map(\.minute) == [0, 150, 240, 300, 345])
        #expect(day.points.map { ($0.score * 10).rounded() / 10 } == [14.1, 23.0, 30.5, 35.3, 38.3])
    }

    @Test func breaksCostWorkButLowerExposureInEveryStory() throws {
        for story in StoryLibrary.allWritten {
            let day = try compare([.push, .push, .push, .push], in: story)
            #expect(day.kind == .withBreaks && day.workDifference > 0, "\(story.scenario)")
            #expect(day.points.allSatisfy { $0.category != .high }, "\(story.scenario)")
            #expect(try compare([.breaks, .breaks, .breaks, .breaks], in: story).kind == .withoutBreaks, "\(story.scenario)")
        }
    }

    @Test func carefulDayComparesWithoutBreaks() throws {
        let day = try compare([.breaks, .breaks, .breaks, .breaks])
        #expect(day.kind == .withoutBreaks)
        #expect(day.work == 9)
        #expect(day.workDifference == -4)
    }

    @Test func stoppedDayStillComparesHonestly() throws {
        let day = try compare([.push, .push, .stop])
        #expect(day.kind == .withBreaks)
        #expect(day.workDifference == 1)
    }

    @Test func everyDayStartsFromTheSamePoint() throws {
        let day = try compare([.push, .breaks, .water, .stop])
        #expect(day.points.first?.score == ExposureModel.start(Story.rider.conditions))
    }
}
