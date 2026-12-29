import Foundation
import SwiftData

/// What a story shift adds to a saved session.
struct StoryRecord {
    let version: Int
    let ending: ShiftEnding
}

/// Adds story details to v1. Every new field is optional, so older shifts open unchanged.
enum HistorySchemaV2: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(2, 0, 0) }
    static var models: [any PersistentModel.Type] { [SavedSession.self, SavedEvent.self] }

    @Model
    final class SavedSession {
        @Attribute(.unique) var id: UUID
        var completedAt: Date
        var scenarioName: String
        var configurationData: Data
        var storyVersion: Int?
        var endingRaw: String?
        @Relationship(deleteRule: .cascade) var events: [SavedEvent]

        init(id: UUID, configuration: ScenarioConfiguration, events: [SimulationEvent], story: StoryRecord?) throws {
            self.id = id
            completedAt = .now
            scenarioName = configuration.scenario.title
            configurationData = try JSONEncoder().encode(configuration)
            storyVersion = story?.version
            endingRaw = story?.ending.rawValue
            self.events = events.map { SavedEvent(event: $0) }
        }
    }

    @Model
    final class SavedEvent {
        var minute: Int
        var score: Double
        var title: String
        var explanation: String
        var choiceID: String?
        var work: Int?

        init(event: SimulationEvent) {
            minute = event.minute
            score = event.score
            title = event.title
            explanation = event.explanation
            choiceID = event.choiceID
            work = event.work
        }
    }
}

typealias SavedSession = HistorySchemaV2.SavedSession

extension HistorySchemaV2.SavedSession {
    var timeline: [SimulationEvent] {
        events.sorted { $0.minute < $1.minute }.map {
            SimulationEvent(minute: $0.minute, score: $0.score, title: $0.title, explanation: $0.explanation,
                            choiceID: $0.choiceID, work: $0.work)
        }
    }

    var ending: ShiftEnding? { endingRaw.flatMap(ShiftEnding.init(rawValue:)) }
    var work: Int { events.compactMap(\.work).reduce(0, +) }

    /// "6 orders" for a story shift, and nothing for an older one.
    var workText: String? {
        guard ending != nil, let configuration, let story = StoryLibrary.story(for: configuration.scenario) else { return nil }
        return story.unit.count(work)
    }

    var configuration: ScenarioConfiguration? {
        let decoded = try? JSONDecoder().decode(ScenarioConfiguration.self, from: configurationData)
        return decoded?.isValid == true ? decoded : nil
    }

    /// The story this shift was played in, when its rules are still the same.
    var story: Story? {
        guard let configuration, let story = StoryLibrary.story(for: configuration.scenario),
              story.version == storyVersion else { return nil }
        return story
    }

    var comparison: DayComparison? {
        guard let story, let configuration else { return nil }
        return DayComparison(story: story, configuration: configuration, events: timeline)
    }
}

enum HistoryMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [HistorySchemaV1.self, HistorySchemaV2.self] }
    static var stages: [MigrationStage] {
        [.lightweight(fromVersion: HistorySchemaV1.self, toVersion: HistorySchemaV2.self)]
    }
}
