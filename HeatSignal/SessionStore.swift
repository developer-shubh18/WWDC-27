import Foundation
import SwiftData

/// The first released history. Never change it: saved shifts on people's phones match it exactly.
enum HistorySchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }
    static var models: [any PersistentModel.Type] { [SavedSession.self, SavedEvent.self] }

    @Model
    final class SavedSession {
        @Attribute(.unique) var id: UUID
        var completedAt: Date
        var scenarioName: String
        var configurationData: Data
        @Relationship(deleteRule: .cascade) var events: [SavedEvent]

        init(id: UUID, configuration: ScenarioConfiguration, events: [SimulationEvent]) throws {
            self.id = id
            completedAt = .now
            scenarioName = configuration.scenario.title
            configurationData = try JSONEncoder().encode(configuration)
            self.events = events.map { SavedEvent(event: $0) }
        }

        var timeline: [SimulationEvent] {
            events.sorted { $0.minute < $1.minute }.map {
                SimulationEvent(minute: $0.minute, score: $0.score, title: $0.title, explanation: $0.explanation)
            }
        }
    }

    @Model
    final class SavedEvent {
        var minute: Int
        var score: Double
        var title: String
        var explanation: String

        init(event: SimulationEvent) {
            minute = event.minute
            score = event.score
            title = event.title
            explanation = event.explanation
        }
    }
}

enum SessionStoreError: Error {
    case invalidSession
}

@MainActor
protocol SessionPersisting {
    func save(id: UUID, configuration: ScenarioConfiguration, events: [SimulationEvent], story: StoryRecord?) throws
}

/// Each write uses its own context so rollback cannot discard unrelated UI changes.
@MainActor
struct SwiftDataSessionRepository: SessionPersisting {
    let container: ModelContainer

    func save(id: UUID, configuration: ScenarioConfiguration, events: [SimulationEvent], story: StoryRecord?) throws {
        let context = ModelContext(container)
        context.autosaveEnabled = false
        try SessionStore.save(id: id, configuration: configuration, events: events, story: story, in: context)
    }
}

@MainActor
enum SessionStore {
    static func container(inMemory: Bool = false, url: URL? = nil) throws -> ModelContainer {
        let schema = Schema(versionedSchema: HistorySchemaV2.self)
        let configuration: ModelConfiguration
        if let url {
            configuration = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        } else {
            configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory, cloudKitDatabase: .none)
        }
        let container = try ModelContainer(for: schema, migrationPlan: HistoryMigrationPlan.self,
                                           configurations: [configuration])
        container.mainContext.autosaveEnabled = false
        return container
    }

    static func save(id: UUID, configuration: ScenarioConfiguration,
                     events: [SimulationEvent], story: StoryRecord?, in context: ModelContext) throws {
        guard configuration.isValid,
              (story != nil) == (configuration.durationMinutes == StoryClock.minutes.last),
              events.map(\.minute) == expectedMinutes(configuration),
              events.allSatisfy({ $0.score.isFinite && (0...100).contains($0.score) }) else {
            throw SessionStoreError.invalidSession
        }
        // A stable run ID makes retries idempotent.
        let existing = try context.fetch(FetchDescriptor<SavedSession>(predicate: #Predicate { $0.id == id }))
        guard existing.isEmpty else { return }
        let session = try SavedSession(id: id, configuration: configuration, events: events, story: story)
        context.insert(session)
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    private static func expectedMinutes(_ configuration: ScenarioConfiguration) -> [Int] {
        configuration.durationMinutes == StoryClock.minutes.last
            ? StoryClock.minutes
            : Array(stride(from: 0, through: configuration.durationMinutes, by: 30))
    }

    static func delete(_ sessions: [SavedSession], in context: ModelContext) throws {
        for session in sessions { context.delete(session) }
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
