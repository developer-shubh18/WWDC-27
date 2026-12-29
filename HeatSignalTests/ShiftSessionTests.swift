import Foundation
import Testing
@testable import HeatSignal

@MainActor
private final class RecordingRepository: SessionPersisting {
    var savedIDs: [UUID] = []
    var savedMinutes: [Int] = []
    var savedStory: StoryRecord?
    var shouldFail = false

    func save(id: UUID, configuration: ScenarioConfiguration, events: [SimulationEvent], story: StoryRecord?) throws {
        savedIDs.append(id)
        savedStory = story
        savedMinutes = events.map(\.minute)
        if shouldFail { throw CocoaError(.fileWriteUnknown) }
    }
}

/// A clock the test moves by hand.
@MainActor
private final class HandClock {
    private(set) var now = ContinuousClock.now
    func wait(_ duration: Duration) { now += duration }
}

@MainActor
struct ShiftSessionTests {
    private let clock = HandClock()

    private func session(_ repository: RecordingRepository) -> ShiftSession {
        let clock = clock
        return ShiftSession(story: .rider, configuration: Story.rider.conditions, repository: repository) { clock.now }
    }

    @Test func aSecondTapCannotSkipAnOutcomeOrChooseUnread() {
        let session = session(RecordingRepository())
        session.choose(session.run.situation.choices[0])
        clock.wait(.milliseconds(250))
        session.proceed()
        #expect(session.run.phase == .outcome)
        clock.wait(.seconds(1))
        session.proceed()
        #expect(session.run.phase == .situation)
        clock.wait(.milliseconds(250))
        session.choose(session.run.situation.choices[0])
        #expect(session.run.phase == .situation)
        #expect(session.run.events.count == 2)
        clock.wait(.seconds(1))
        session.choose(session.run.situation.choices[0])
        #expect(session.run.events.count == 3)
    }

    @Test func aSecondTapCannotSkipAnEmergencyReply() throws {
        let session = session(RecordingRepository())
        while session.run.phase != .emergency(0) {
            if session.run.phase == .situation { session.choose(session.run.situation.choices[0]) } else { session.proceed() }
            clock.wait(.seconds(1))
        }
        let right = try #require(session.run.story.emergency[0].choices.first { $0.isRight })
        session.answer(right)
        clock.wait(.milliseconds(250))
        session.proceed()
        #expect(session.run.phase == .emergency(0))
        #expect(session.run.emergencyReply == right.reply)
    }

    @Test func aSecondTapOnReplayDoesNotChoose() {
        let session = session(RecordingRepository())
        playToEnding(session)
        #expect(session.restart())
        clock.wait(.milliseconds(250))
        session.choose(session.run.situation.choices[0])
        #expect(session.run.phase == .situation)
        #expect(session.run.events.count == 1)
    }

    private func playToEnding(_ session: ShiftSession) {
        var steps = 0
        while session.run.phase != .ending && steps < 50 {
            steps += 1
            if session.run.phase == .situation { session.choose(session.run.situation.choices[0]) }
            clock.wait(.seconds(1))
            if case .emergency(let step) = session.run.phase {
                for choice in session.run.story.emergency[step].choices {
                    session.answer(choice)
                    clock.wait(.seconds(1))
                }
            }
            session.proceed()
            clock.wait(.seconds(1))
        }
    }

    @Test func savesOnceWhenTheEndingAppears() {
        let repository = RecordingRepository()
        let session = session(repository)
        session.save()
        #expect(repository.savedIDs.isEmpty)
        playToEnding(session)
        #expect(session.run.phase == .ending)
        #expect(repository.savedIDs == [session.runID])
        #expect(repository.savedMinutes == [0, 150, 240, 300, 345])
        #expect(repository.savedStory?.version == Story.rider.version)
        #expect(repository.savedStory?.ending == session.run.ending)
        #expect(session.saveState == .saved)
        session.save()
        #expect(repository.savedIDs.count == 1)
    }

    @Test func failedSaveKeepsTheShiftUntilRetriedOrDiscarded() {
        let repository = RecordingRepository()
        repository.shouldFail = true
        let session = session(repository)
        playToEnding(session)
        let id = session.runID
        #expect(session.saveState == .failed)
        #expect(!session.restart())
        #expect(session.run.phase == .ending)
        repository.shouldFail = false
        session.save()
        #expect(repository.savedIDs == [id, id])
        #expect(session.restart())
        #expect(session.runID != id)
        #expect(session.run.events.count == 1)
        #expect(session.saveState == .notSaved)
    }

    @Test func unfinishedShiftNeedsAnExplicitDiscard() {
        let session = session(RecordingRepository())
        session.choose(session.run.situation.choices[0])
        #expect(!session.canLeaveWithoutDiscard)
        #expect(!session.restart())
        #expect(session.restart(discardUnsaved: true))
        #expect(session.run.phase == .situation)
    }
}
