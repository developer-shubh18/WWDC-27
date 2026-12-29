import Foundation

// The street vendor's day. Change the words freely: the tests check length,
// sources and safety rules, and nothing else depends on the wording.
extension Story {
    nonisolated static var vendor: Story {
        Story(
            scenario: .vending,
            version: 1,
            intro: String(localized: "You fry snacks at a street stall. Lunch is your best hour."),
            coworker: "Meena",
            unit: .sales,
            conditions: ScenarioConfiguration(scenario: .vending, temperatureCelsius: 36, humidityPercentage: 65,
                                              activity: .light, directSun: true, protectiveClothing: false,
                                              durationMinutes: 345),
            opening: Situation(
                id: "vendor-start", minute: 0,
                text: String(localized: "Two pitches are free: the sunny gate, or the shaded side street."),
                choices: [
                    Choice(id: "vendor-start-sun", title: String(localized: "Take the sunny gate"), kind: .push, work: 3,
                           outcome: String(localized: "Customers from the first minute. The sun never moves off you."),
                           why: HealthLine(text: String(localized: "More sun calls for shorter work and longer rest."), source: .recommendations)),
                    Choice(id: "vendor-start-shade", title: String(localized: "Take the shaded side"), kind: .breaks, work: 2,
                           outcome: String(localized: "Fewer people pass, but the shade lasts all morning."),
                           why: HealthLine(text: String(localized: "Resting in shade helps you recover faster."), source: .waterRestShade))
                ]),
            peak: Situation(
                id: "vendor-peak", minute: 150,
                text: String(localized: "The lunch rush arrives. You stand over a hot griddle, and your water is gone."),
                choices: [
                    Choice(id: "vendor-peak-work", title: String(localized: "Work straight through"), kind: .push, work: 3,
                           outcome: String(localized: "Everything sells. You haven't had a drink since morning."),
                           why: HealthLine(text: String(localized: "Drink regularly through the shift, thirsty or not."), source: .waterRestShade)),
                    Choice(id: "vendor-peak-cover", title: String(localized: "Let Meena cover while you cool off"), kind: .breaks, work: 2,
                           outcome: String(localized: "Meena serves while you fill your bottle in the shade."),
                           why: HealthLine(text: String(localized: "Looking out for each other helps spot trouble early."), source: .recommendations)),
                    Choice(id: "vendor-peak-close", title: String(localized: "Close for the rush"), kind: .stop, work: 0,
                           outcome: String(localized: "You miss the best hour, and you cool down."),
                           why: HealthLine(text: String(localized: "The hotter it is, the shorter the work should be."), source: .recommendations))
                ]),
            checkLower: SharedScenes.comfortable(id: "vendor-check-lower", pushWork: 2, breakWork: 1),
            checkElevated: SharedScenes.uncomfortable(id: "vendor-check-elevated", pushWork: 2, waterWork: 2, breakWork: 1),
            last: Situation(
                id: "vendor-last", minute: 300,
                text: String(localized: "Stock is left, and the school crowd is coming. There is no shade here now."),
                choices: [
                    Choice(id: "vendor-last-stay", title: String(localized: "Stay in the sun"), kind: .push, work: 3,
                           outcome: String(localized: "You sell nearly all of it, squinting into the sun."),
                           why: HealthLine(text: String(localized: "Heat, sun and heavy work each call for more rest."), source: .recommendations)),
                    Choice(id: "vendor-last-move", title: String(localized: "Move to shade, sell less"), kind: .breaks, work: 2,
                           outcome: String(localized: "Fewer children find you, but you are out of the sun."),
                           why: HealthLine(text: String(localized: "As heat stress rises, breaks should get longer and more frequent."), source: .waterRestShade)),
                    Choice(id: "vendor-last-pack", title: String(localized: "Pack up"), kind: .stop, work: 0,
                           outcome: String(localized: "The rest goes unsold. You find somewhere cool."),
                           why: HealthLine(text: String(localized: "Limit time in the heat, and recover somewhere cool."), source: .recommendations))
                ]),
            emergencyOpening: String(localized: "At the next stall, Meena is slurring and giving odd answers. Meena doesn't know where you are.")
        )
    }
}
