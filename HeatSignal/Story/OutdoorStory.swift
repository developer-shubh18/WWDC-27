import Foundation

// The outdoor crew's day. Change the words freely: the tests check length,
// sources and safety rules, and nothing else depends on the wording.
extension Story {
    nonisolated static var outdoor: Story {
        Story(
            scenario: .outdoor,
            version: 1,
            intro: String(localized: "You move materials on a building site, in a thick vest and gloves."),
            coworker: "Daniel",
            unit: .loads,
            conditions: ScenarioConfiguration(scenario: .outdoor, temperatureCelsius: 37, humidityPercentage: 45,
                                              activity: .strenuous, directSun: true, protectiveClothing: true,
                                              durationMinutes: 345),
            opening: Situation(
                id: "outdoor-start", minute: 0,
                text: String(localized: "It is your first day back after two weeks away. The boss gives you a full load."),
                choices: [
                    Choice(id: "outdoor-start-full", title: String(localized: "Take the full load"), kind: .push, work: 3,
                           outcome: String(localized: "You keep up with the crew, but it is hard going."),
                           why: HealthLine(text: String(localized: "Most heat-related deaths at work happen in the first week on the job."), source: .newWorkers)),
                    Choice(id: "outdoor-start-gradual", title: String(localized: "Ask to build up gradually"), kind: .breaks, work: 2,
                           outcome: String(localized: "The boss isn't pleased, but agrees."),
                           why: HealthLine(text: String(localized: "After a week or more away, ease back into the heat."), source: .newWorkers))
                ]),
            peak: Situation(
                id: "outdoor-peak", minute: 150,
                text: String(localized: "It is break time, but the crew works on. You are lifting in a thick vest."),
                choices: [
                    Choice(id: "outdoor-peak-work", title: String(localized: "Work on with them"), kind: .push, work: 2,
                           outcome: String(localized: "The pile shrinks. Nobody has rested."),
                           why: HealthLine(text: String(localized: "In hot conditions, skipping breaks is not safe."), source: .waterRestShade)),
                    Choice(id: "outdoor-peak-drink", title: String(localized: "Drink and carry on"), kind: .water, work: 2,
                           outcome: String(localized: "A quick drink, then back to lifting."),
                           why: HealthLine(text: String(localized: "Water matters, but you still need rest breaks."), source: .waterRestShade)),
                    Choice(id: "outdoor-peak-break", title: String(localized: "Take the break and invite them"), kind: .breaks, work: 1,
                           outcome: String(localized: "Two of them join you in the shade."),
                           why: HealthLine(text: String(localized: "Protective clothing adds heat, so rest more."), source: .recommendations))
                ]),
            checkLower: SharedScenes.comfortable(id: "outdoor-check-lower", pushWork: 2, breakWork: 1),
            checkElevated: SharedScenes.uncomfortable(id: "outdoor-check-elevated", pushWork: 2, waterWork: 1, breakWork: 1),
            last: Situation(
                id: "outdoor-last", minute: 300,
                text: String(localized: "The truck arrives late. Everyone wants it empty before going home."),
                choices: [
                    Choice(id: "outdoor-last-now", title: String(localized: "Unload it all now"), kind: .push, work: 3,
                           outcome: String(localized: "The truck is empty, and you never stopped."),
                           why: HealthLine(text: String(localized: "Heavier work in the heat calls for more rest."), source: .recommendations)),
                    Choice(id: "outdoor-last-turns", title: String(localized: "Unload in turns with Daniel"), kind: .breaks, work: 2,
                           outcome: String(localized: "One lifts while the other rests. It takes longer."),
                           why: HealthLine(text: String(localized: "Sharing a heavy job is one way to reduce heat stress."), source: .recommendations)),
                    Choice(id: "outdoor-last-tomorrow", title: String(localized: "Ask to finish in the morning"), kind: .stop, work: 0,
                           outcome: String(localized: "The boss sighs, then agrees."),
                           why: HealthLine(text: String(localized: "Limit time in the heat, and recover somewhere cool."), source: .recommendations))
                ]),
            emergencyOpening: String(localized: "By the truck, Daniel is slurring and giving odd answers. Daniel doesn't know where you are.")
        )
    }
}
