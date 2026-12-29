import Foundation
import SwiftData
import Testing
@testable import HeatSignal

@MainActor
private final class RecordingHapticOutput: HapticOutput {
    var cues: [HapticCue] = []
    var stopCount = 0
    var shouldFail = false

    func play(_ cue: HapticCue) throws {
        if shouldFail { throw CocoaError(.featureUnsupported) }
        cues.append(cue)
    }

    func stop() { stopCount += 1 }
}

@MainActor
private final class FailingSessionRepository: SessionPersisting {
    var attempts: [UUID] = []
    var shouldFail = true

    func save(id: UUID, configuration: ScenarioConfiguration, events: [SimulationEvent]) throws {
        attempts.append(id)
        if shouldFail { throw CocoaError(.fileWriteUnknown) }
    }
}

@MainActor
struct HeatSignalTests {
    @Test func failedSaveRetryAndReplayLifecycle() {
        let repository = FailingSessionRepository()
        let session = SimulationSession(configuration: ScenarioConfiguration(), repository: repository)
        let initialID = session.runID
        session.save()
        #expect(repository.attempts.isEmpty)
        for _ in 0..<4 { session.decide(.work) }
        #expect(session.saveState == .failed)
        #expect(!session.canLeaveWithoutDiscard)
        #expect(!session.restart())
        #expect(session.runID == initialID)
        #expect(!session.decide(.cool))
        repository.shouldFail = false
        session.save()
        #expect(repository.attempts == [initialID, initialID])
        #expect(session.saveState == .saved)
        session.save()
        #expect(repository.attempts.count == 2)
        #expect(session.restart())
        #expect(session.runID != initialID)
        #expect(session.model.events.count == 1)
        #expect(session.saveState == .notSaved)
    }

    @Test func explicitDiscardRestartsFailedSession() {
        let session = SimulationSession(configuration: ScenarioConfiguration(), repository: FailingSessionRepository())
        for _ in 0..<4 { session.decide(.water) }
        #expect(session.saveState == .failed)
        #expect(session.restart(discardUnsaved: true))
        #expect(!session.model.isComplete)
    }

    @Test func historyRejectsIncompleteAndMalformedSessions() throws {
        let container = try SessionStore.container(inMemory: true)
        let model = SimulationViewModel(configuration: ScenarioConfiguration())
        #expect(throws: SessionStoreError.self) {
            try SessionStore.save(id: UUID(), configuration: model.configuration, events: model.events, in: container.mainContext)
        }
        for _ in 0..<4 { model.decide(.water) }
        var malformed = model.events
        malformed[2] = SimulationEvent(minute: 60, score: .nan, title: "", explanation: "")
        #expect(throws: SessionStoreError.self) {
            try SessionStore.save(id: UUID(), configuration: model.configuration, events: malformed, in: container.mainContext)
        }
        #expect(try container.mainContext.fetchCount(FetchDescriptor<SavedSession>()) == 0)
    }

    @Test func repositorySavesCompletedSessionAndStableTimelineIdentity() throws {
        let container = try SessionStore.container(inMemory: true)
        let session = SimulationSession(configuration: ScenarioConfiguration(),
                                        repository: SwiftDataSessionRepository(container: container))
        for _ in 0..<4 { session.decide(.shade) }
        #expect(session.saveState == .saved)
        let context = ModelContext(container)
        let saved = try #require(context.fetch(FetchDescriptor<SavedSession>()).first)
        #expect(saved.id == session.runID)
        #expect(saved.timeline.map(\.id) == saved.timeline.map(\.id))
        #expect(saved.timeline.map(\.minute) == [0, 30, 60, 90, 120])
    }

    @Test func engineRejectsInvalidInputs() {
        var configuration = ScenarioConfiguration()
        configuration.temperatureCelsius = .nan
        #expect(HeatRiskEngine.initialScore(for: configuration) == nil)
        configuration.temperatureCelsius = 32
        configuration.humidityPercentage = 101
        #expect(HeatRiskEngine.initialScore(for: configuration) == nil)
        configuration.humidityPercentage = 60
        configuration.durationMinutes = 0
        #expect(HeatRiskEngine.initialScore(for: configuration) == nil)
    }

    @Test func categoriesAndRecovery() {
        #expect(HeatRiskEngine.category(for: 34.9) == .lower)
        #expect(HeatRiskEngine.category(for: 35) == .elevated)
        #expect(HeatRiskEngine.category(for: 65) == .high)
        #expect(HeatRiskEngine.nextScore(95, decision: .work, activity: .strenuous) == 100)
        #expect(HeatRiskEngine.nextScore(5, decision: .cool, activity: .light) == 0)
        #expect(HeatRiskEngine.nextScore(60, decision: .water, activity: .light) == 60)
        #expect(HeatRiskEngine.nextScore(60, decision: .shade, activity: .light) < 60)
    }

    @Test func completionAndReplay() {
        let model = SimulationViewModel(configuration: ScenarioConfiguration())
        for _ in 0..<4 { model.decide(.work) }
        #expect(model.isComplete)
        #expect(model.events.map(\.minute) == [0, 30, 60, 90, 120])
        model.decide(.cool)
        #expect(model.events.count == 5)
        model.restart()
        #expect(!model.isComplete)
        #expect(model.events.count == 1)
        #expect(model.score == 48)
    }

    @Test func historySaveRetryAndCascadeDeletion() throws {
        let container = try SessionStore.container(inMemory: true)
        let context = container.mainContext
        let model = SimulationViewModel(configuration: ScenarioConfiguration())
        for _ in 0..<4 { model.decide(.shade) }
        let id = UUID()
        try SessionStore.save(id: id, configuration: model.configuration, events: model.events, in: context)
        try SessionStore.save(id: id, configuration: model.configuration, events: model.events, in: context)
        let freshContext = ModelContext(container)
        let sessions = try freshContext.fetch(FetchDescriptor<SavedSession>())
        #expect(sessions.count == 1)
        let session = try #require(sessions.first)
        #expect(session.events.count == 5)
        #expect(session.timeline.map(\.minute) == [0, 30, 60, 90, 120])
        let configuration = try JSONDecoder().decode(ScenarioConfiguration.self, from: session.configurationData)
        #expect(configuration.scenario == .delivery)
        try SessionStore.delete(sessions, in: freshContext)
        #expect(try freshContext.fetchCount(FetchDescriptor<SavedSession>()) == 0)
        #expect(try freshContext.fetchCount(FetchDescriptor<HistorySchemaV1.SavedEvent>()) == 0)
    }

    @Test func diskHistorySurvivesContainerReopen() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let schema = Schema(versionedSchema: HistorySchemaV1.self)
        let configuration = ModelConfiguration(schema: schema, url: directory.appending(path: "history.store"), cloudKitDatabase: .none)
        let id = UUID()
        do {
            let container = try ModelContainer(for: schema, migrationPlan: HistoryMigrationPlan.self, configurations: [configuration])
            let model = SimulationViewModel(configuration: ScenarioConfiguration())
            for _ in 0..<4 { model.decide(.water) }
            try SessionStore.save(id: id, configuration: model.configuration, events: model.events, in: container.mainContext)
        }
        let reopened = try ModelContainer(for: schema, migrationPlan: HistoryMigrationPlan.self, configurations: [configuration])
        let sessions = try reopened.mainContext.fetch(FetchDescriptor<SavedSession>())
        #expect(sessions.count == 1)
        #expect(sessions.first?.id == id)
        #expect(sessions.first?.events.count == 5)
    }

    @Test func hapticIntegrationHonorsPreferencesAndRecovers() throws {
        let suite = "HeatSignalHaptics." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let output = RecordingHapticOutput()
        let guidance = GuidanceService(defaults: defaults, haptics: output)
        let model = SimulationViewModel(configuration: ScenarioConfiguration())
        guidance.play(category: model.category)
        model.decide(.work)
        guidance.play(category: model.category)
        guidance.play(category: .high, emergency: true)
        #expect(output.cues == [.elevated, HapticCue(category: model.category), .emergency])
        defaults.set(false, forKey: "hapticsEnabled")
        guidance.play(category: .high)
        #expect(output.cues.count == 3)
        guidance.stop()
        #expect(output.stopCount == 1)
        defaults.set(true, forKey: "hapticsEnabled")
        output.shouldFail = true
        guidance.play(category: .high)
        #expect(guidance.hapticMessage != nil)
        output.shouldFail = false
        guidance.play(category: .lower)
        #expect(output.cues.last == .lower)
        #expect(guidance.hapticMessage == nil)
        #expect(!guidance.isSpeaking)
    }

    @Test func cuePlaysOnlyWhenCategoryChanges() throws {
        let suite = "HeatSignalCues." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let output = RecordingHapticOutput()
        let guidance = GuidanceService(defaults: defaults, haptics: output)
        guidance.playChange(from: .lower, to: .lower)
        #expect(output.cues.isEmpty)
        guidance.playChange(from: .lower, to: .elevated)
        guidance.playChange(from: .elevated, to: .elevated)
        guidance.playChange(from: .high, to: .elevated)
        #expect(output.cues == [.elevated, .elevated])
    }

    @Test func feedbackPreferencesAndPatterns() throws {
        let suite = "HeatSignalChecks." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(false, forKey: "audioEnabled")
        defaults.set(false, forKey: "hapticsEnabled")
        let guidance = GuidanceService(defaults: defaults, haptics: RecordingHapticOutput())
        guidance.speak("This should remain silent.")
        guidance.play(category: .high)
        #expect(!guidance.isSpeaking)
        #expect(guidance.audioMessage == nil)
        #expect(GuidanceService.pulseCount(category: .lower) == 1)
        #expect(GuidanceService.pulseCount(category: .elevated) == 2)
        #expect(GuidanceService.pulseCount(category: .high) == 3)
        #expect(GuidanceService.pulseCount(category: .high, emergency: true) == 4)
        let reloaded = try #require(UserDefaults(suiteName: suite))
        #expect(!reloaded.bool(forKey: "audioEnabled"))
        #expect(!reloaded.bool(forKey: "hapticsEnabled"))
    }
}
