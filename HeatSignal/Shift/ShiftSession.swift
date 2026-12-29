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
    @ObservationIgnored private let now: () -> ContinuousClock.Instant
    @ObservationIgnored private var changedAt: ContinuousClock.Instant?
    /// A tap this soon after the screen changed was meant for the screen before.
    private static let settleTime = Duration.milliseconds(500)

    var canLeaveWithoutDiscard: Bool { saveState == .saved }

    init(story: Story, configuration: ScenarioConfiguration, repository: any SessionPersisting,
         now: @escaping () -> ContinuousClock.Instant = { .now }) {
        run = ShiftRun(story: story, configuration: configuration)
        self.repository = repository
        self.now = now
    }

    @discardableResult
    func choose(_ choice: Choice) -> Bool {
        guard hasSettled, run.choose(choice) else { return false }
        changedAt = now()
        return true
    }

    /// True when the answer got a reply, right or wrong.
    @discardableResult
    func answer(_ choice: EmergencyChoice) -> Bool {
        guard hasSettled else { return false }
        run.answer(choice)
        changedAt = now()
        return run.emergencyReply == choice.reply
    }

    private var hasSettled: Bool {
        guard let changedAt else { return true }
        return now() - changedAt >= Self.settleTime
    }

    func proceed() {
        guard hasSettled else { return }
        run.proceed()
        changedAt = now()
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
        changedAt = now()
        return true
    }
}
