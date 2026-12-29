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
struct HeatSignalTests {
    /// A shift as the first version of the app recorded it: every 30 minutes, with no story.
    private let earlierShift = [0, 30, 60, 90, 120].map {
        SimulationEvent(minute: $0, score: 48, title: "Rest in shade", explanation: "A break.")
    }

    @Test func historyRejectsIncompleteAndMalformedSessions() throws {
        let container = try SessionStore.container(inMemory: true)
        #expect(throws: SessionStoreError.self) {
            try SessionStore.save(id: UUID(), configuration: ScenarioConfiguration(), events: Array(earlierShift.prefix(1)),
                                  story: nil, in: container.mainContext)
        }
        var malformed = earlierShift
        malformed[2] = SimulationEvent(minute: 60, score: .nan, title: "", explanation: "")
        #expect(throws: SessionStoreError.self) {
            try SessionStore.save(id: UUID(), configuration: ScenarioConfiguration(), events: malformed, story: nil, in: container.mainContext)
        }
        #expect(try container.mainContext.fetchCount(FetchDescriptor<SavedSession>()) == 0)
    }

    @Test func repositorySavesCompletedSessionAndStableTimelineIdentity() throws {
        let container = try SessionStore.container(inMemory: true)
        let session = ShiftSession(story: .rider, configuration: Story.rider.conditions,
                                   repository: SwiftDataSessionRepository(container: container))
        while session.run.phase != .ending {
            if session.run.phase == .situation { session.run.choose(session.run.situation.choices[1]) }
            if case .emergency(let step) = session.run.phase {
                for choice in session.run.story.emergency[step].choices { session.run.answer(choice) }
            }
            session.proceed()
        }
        #expect(session.saveState == .saved)
        let context = ModelContext(container)
        let saved = try #require(context.fetch(FetchDescriptor<SavedSession>()).first)
        #expect(saved.id == session.runID)
        #expect(saved.timeline.map(\.id) == saved.timeline.map(\.id))
        #expect(saved.timeline.map(\.minute) == [0, 150, 240, 300, 345])
        #expect(saved.ending == .finished)
    }

    @Test func configurationRejectsInvalidInputs() {
        var configuration = ScenarioConfiguration()
        #expect(configuration.isValid)
        configuration.temperatureCelsius = .nan
        #expect(!configuration.isValid)
        configuration.temperatureCelsius = 32
        configuration.humidityPercentage = 101
        #expect(!configuration.isValid)
        configuration.humidityPercentage = 60
        configuration.durationMinutes = 0
        #expect(!configuration.isValid)
    }

    @Test func categoriesKeepTheirThresholds() {
        #expect(ExposureCategory(score: 34.9) == .lower)
        #expect(ExposureCategory(score: 35) == .elevated)
        #expect(ExposureCategory(score: 64.9) == .elevated)
        #expect(ExposureCategory(score: 65) == .high)
    }

    @Test func historySaveRetryAndCascadeDeletion() throws {
        let container = try SessionStore.container(inMemory: true)
        let context = container.mainContext
        let id = UUID()
        try SessionStore.save(id: id, configuration: ScenarioConfiguration(), events: earlierShift, story: nil, in: context)
        try SessionStore.save(id: id, configuration: ScenarioConfiguration(), events: earlierShift, story: nil, in: context)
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
        #expect(try freshContext.fetchCount(FetchDescriptor<HistorySchemaV2.SavedEvent>()) == 0)
    }

    @Test func diskHistorySurvivesContainerReopen() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "history.store")
        let id = UUID()
        do {
            let container = try SessionStore.container(url: url)
            try SessionStore.save(id: id, configuration: ScenarioConfiguration(), events: earlierShift, story: nil, in: container.mainContext)
        }
        let reopened = try SessionStore.container(url: url)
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
        guidance.play(category: .elevated)
        guidance.play(category: .high)
        guidance.play(category: .high, emergency: true)
        #expect(output.cues == [.elevated, .high, .emergency])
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
