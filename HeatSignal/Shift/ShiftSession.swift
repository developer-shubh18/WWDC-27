import Foundation
import Observation

/// Saves one playthrough and makes sure it is never lost without an explicit discard.
@MainActor @Observable
final class ShiftSession {
    enum SaveState: Equatable {
        case notSaved, saved, failed
    }

    let run: ShiftRun
    private(set) var runID = UUID()
    private(set) var saveState = SaveState.notSaved
    @ObservationIgnored private let repository: any SessionPersisting

    var canLeaveWithoutDiscard: Bool { saveState == .saved }

    init(story: Story, configuration: ScenarioConfiguration, repository: any SessionPersisting) {
        run = ShiftRun(story: story, configuration: configuration)
        self.repository = repository
    }

    func proceed() {
        run.proceed()
        if run.phase == .ending { save() }
    }

    func save() {
        guard run.phase == .ending, saveState != .saved else { return }
        do {
            try repository.save(id: runID, configuration: run.configuration, events: run.events,
                                story: StoryRecord(version: run.story.version, ending: run.ending))
            saveState = .saved
        } catch {
            saveState = .failed
        }
    }

    @discardableResult
    func restart(discardUnsaved: Bool = false) -> Bool {
        guard canLeaveWithoutDiscard || discardUnsaved else { return false }
        runID = UUID()
        saveState = .notSaved
        run.restart()
        return true
    }
}
