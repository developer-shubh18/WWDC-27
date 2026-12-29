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

@MainActor
struct ShiftSessionTests {
    private func session(_ repository: RecordingRepository) -> ShiftSession {
        ShiftSession(story: .rider, configuration: Story.rider.conditions, repository: repository)
    }

    private func playToEnding(_ session: ShiftSession) {
        var steps = 0
        while session.run.phase != .ending && steps < 50 {
            steps += 1
            if session.run.phase == .situation { session.run.choose(session.run.situation.choices[0]) }
            if case .emergency(let step) = session.run.phase {
                for choice in session.run.story.emergency[step].choices { session.run.answer(choice) }
            }
            session.proceed()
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
        session.run.choose(session.run.situation.choices[0])
        #expect(!session.canLeaveWithoutDiscard)
        #expect(!session.restart())
        #expect(session.restart(discardUnsaved: true))
        #expect(session.run.phase == .situation)
    }
}
