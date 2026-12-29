import Foundation
import SwiftData
import Testing
@testable import HeatSignal

@MainActor
struct HistoryMigrationTests {
    private func temporaryStore() throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appending(path: "history.store")
    }

    private func finishedRun() -> ShiftRun {
        let run = ShiftRun(story: .rider, configuration: Story.rider.conditions)
        while run.phase == .situation {
            run.choose(run.situation.choices[0])
            run.proceed()
        }
        if run.phase == .coolingDown { run.proceed() }
        return run
    }

    private let oldEvents = [0, 30, 60].map {
        SimulationEvent(minute: $0, score: Double(40 + $0 / 10), title: "Event \($0)", explanation: "Why \($0)")
    }
    private var oldConfiguration: ScenarioConfiguration {
        var configuration = ScenarioConfiguration()
        configuration.durationMinutes = 60
        return configuration
    }

    @Test func v1StoreOpensWithNothingLost() throws {
        let url = try temporaryStore()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let id = UUID()
        do {
            let schema = Schema(versionedSchema: HistorySchemaV1.self)
            let old = try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)])
            old.mainContext.insert(try HistorySchemaV1.SavedSession(id: id, configuration: oldConfiguration, events: oldEvents))
            try old.mainContext.save()
        }
        let container = try SessionStore.container(url: url)
        let sessions = try container.mainContext.fetch(FetchDescriptor<SavedSession>())
        let session = try #require(sessions.first)
        #expect(sessions.count == 1)
        #expect(session.id == id)
        #expect(session.scenarioName == "Delivery rider")
        #expect(session.timeline.map(\.minute) == [0, 30, 60])
        #expect(session.timeline.map(\.title) == ["Event 0", "Event 30", "Event 60"])
        #expect(session.timeline.map(\.score) == [40, 43, 46])
        #expect(session.storyVersion == nil)
        #expect(session.ending == nil)
        #expect(session.comparison == nil)
        #expect(session.timeline.allSatisfy { $0.choiceID == nil && $0.work == nil })
    }

    @Test func storyShiftRoundTrips() throws {
        let container = try SessionStore.container(inMemory: true)
        let run = finishedRun()
        try SessionStore.save(id: UUID(), configuration: run.configuration, events: run.events,
                              story: StoryRecord(version: run.story.version, ending: run.ending), in: container.mainContext)
        let saved = try #require(ModelContext(container).fetch(FetchDescriptor<SavedSession>()).first)
        #expect(saved.ending == .stopped)
        #expect(saved.storyVersion == 1)
        #expect(saved.timeline.map(\.minute) == [0, 150, 240, 300, 345])
        #expect(saved.timeline.map(\.choiceID) == run.events.map(\.choiceID))
        #expect(saved.work == 6)
        #expect(saved.comparison?.workDifference == 1)
    }

    @Test func changedStoryVersionHidesComparison() throws {
        let container = try SessionStore.container(inMemory: true)
        let run = finishedRun()
        try SessionStore.save(id: UUID(), configuration: run.configuration, events: run.events,
                              story: StoryRecord(version: 99, ending: run.ending), in: container.mainContext)
        let saved = try #require(container.mainContext.fetch(FetchDescriptor<SavedSession>()).first)
        #expect(saved.comparison == nil)
        #expect(saved.timeline.count == 5)
    }

    @Test func saveRejectsWrongStoryTimes() throws {
        let container = try SessionStore.container(inMemory: true)
        let run = finishedRun()
        let record = StoryRecord(version: 1, ending: .finished)
        #expect(throws: SessionStoreError.self) {
            try SessionStore.save(id: UUID(), configuration: run.configuration, events: Array(run.events.dropLast()),
                                  story: record, in: container.mainContext)
        }
        #expect(throws: SessionStoreError.self) {
            try SessionStore.save(id: UUID(), configuration: oldConfiguration, events: oldEvents,
                                  story: record, in: container.mainContext)
        }
        #expect(try container.mainContext.fetchCount(FetchDescriptor<SavedSession>()) == 0)
    }

    @Test func oldThirtyMinutePatternStillValid() throws {
        let container = try SessionStore.container(inMemory: true)
        try SessionStore.save(id: UUID(), configuration: oldConfiguration, events: oldEvents, story: nil, in: container.mainContext)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<SavedSession>()) == 1)
    }
}
