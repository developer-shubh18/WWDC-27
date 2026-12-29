import Foundation
import Observation

@MainActor
protocol SessionPersisting {
    func save(id: UUID, configuration: ScenarioConfiguration, events: [SimulationEvent], story: StoryRecord?) throws
}

/// Owns the lifecycle of one practice run. Views only present this state.
@MainActor @Observable
final class SimulationSession {
    enum SaveState: Equatable {
        case notSaved, saved, failed
    }

    let model: SimulationViewModel
    private(set) var runID = UUID()
    private(set) var saveState = SaveState.notSaved
    @ObservationIgnored private let repository: any SessionPersisting

    var canLeaveWithoutDiscard: Bool { saveState == .saved }

    init(configuration: ScenarioConfiguration, repository: any SessionPersisting) {
        model = SimulationViewModel(configuration: configuration)
        self.repository = repository
    }

    @discardableResult
    func decide(_ decision: WorkDecision) -> Bool {
        guard !model.isComplete, !model.events.isEmpty else { return false }
        model.decide(decision)
        if model.isComplete { save() }
        return true
    }

    func save() {
        guard model.isComplete, saveState != .saved else { return }
        do {
            try repository.save(id: runID, configuration: model.configuration, events: model.events, story: nil)
            saveState = .saved
        } catch {
            saveState = .failed
        }
    }

    /// A failed save must never be lost through a replay without explicit discard.
    @discardableResult
    func restart(discardUnsaved: Bool = false) -> Bool {
        guard canLeaveWithoutDiscard || discardUnsaved else { return false }
        runID = UUID()
        saveState = .notSaved
        model.restart()
        return true
    }
}
