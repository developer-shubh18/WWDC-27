import Foundation
import SwiftData
import Testing
@testable import HeatSignal

@MainActor
struct HeatSignalTests {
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

    @Test func feedbackPreferencesAndPatterns() throws {
        let suite = "HeatSignalChecks." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(false, forKey: "audioEnabled")
        defaults.set(false, forKey: "hapticsEnabled")
        let guidance = GuidanceService(defaults: defaults)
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
