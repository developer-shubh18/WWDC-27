import Foundation

// The delivery rider's day. Change the words freely: the tests check length,
// sources and safety rules, and nothing else depends on the wording.
extension Story {
    nonisolated static var rider: Story {
        Story(
            scenario: .delivery,
            version: 1,
            intro: String(localized: "You deliver by bike. Every order counts, and today will be hot."),
            coworker: "Arjun",
            unit: .orders,
            conditions: ScenarioConfiguration(scenario: .delivery, temperatureCelsius: 38, humidityPercentage: 50,
                                              activity: .moderate, directSun: true, protectiveClothing: false,
                                              durationMinutes: 345),
            opening: Situation(
                id: "rider-start", minute: 0,
                text: String(localized: "Orders are already waiting. Your water bottle is half empty."),
                choices: [
                    Choice(id: "rider-start-ride", title: String(localized: "Ride now"), kind: .push, work: 3,
                           outcome: String(localized: "Three quick orders. The bottle is nearly empty."),
                           why: HealthLine(text: String(localized: "Don't wait until you feel thirsty to drink."), source: .waterRestShade)),
                    Choice(id: "rider-start-fill", title: String(localized: "Fill up and wet a towel"), kind: .breaks, work: 2,
                           outcome: String(localized: "You miss one order, but leave with a full bottle."),
                           why: HealthLine(text: String(localized: "Drink regularly through the shift, thirsty or not."), source: .waterRestShade))
                ]),
            peak: Situation(
                id: "rider-peak", minute: 150,
                text: String(localized: "The app pings: three deliveries in an hour earns a bonus. It is the hottest stretch of the day."),
                choices: [
                    Choice(id: "rider-peak-all", title: String(localized: "Take all three"), kind: .push, work: 3,
                           outcome: String(localized: "All three delivered, with no shade between them."),
                           why: HealthLine(text: String(localized: "Heat, sun and heavy work each call for more rest."), source: .recommendations)),
                    Choice(id: "rider-peak-one", title: String(localized: "Take one, then rest in shade"), kind: .breaks, work: 1,
                           outcome: String(localized: "One delivered, then ten minutes under a shop awning."),
                           why: HealthLine(text: String(localized: "As heat stress rises, breaks should get longer and more frequent."), source: .waterRestShade)),
                    Choice(id: "rider-peak-skip", title: String(localized: "Skip it"), kind: .stop, work: 0,
                           outcome: String(localized: "The bonus goes to someone else. You cool down."),
                           why: HealthLine(text: String(localized: "The hotter it is, the shorter the work should be."), source: .recommendations))
                ]),
            checkLower: SharedScenes.comfortable(id: "rider-check-lower", pushWork: 2, breakWork: 1),
            checkElevated: SharedScenes.uncomfortable(id: "rider-check-elevated", pushWork: 2, waterWork: 1, breakWork: 1),
            last: Situation(
                id: "rider-last", minute: 300,
                text: String(localized: "One long delivery is left. There is no shade on the route."),
                choices: [
                    Choice(id: "rider-last-now", title: String(localized: "Take it now"), kind: .push, work: 1,
                           outcome: String(localized: "Delivered, after forty minutes in full sun."),
                           why: HealthLine(text: String(localized: "More sun calls for shorter work and longer rest."), source: .recommendations)),
                    Choice(id: "rider-last-later", title: String(localized: "Go later, with a shaded stop"), kind: .breaks, work: 1,
                           outcome: String(localized: "It arrives late, and the customer grumbles."),
                           why: HealthLine(text: String(localized: "Rest long enough to recover before you start again."), source: .waterRestShade)),
                    Choice(id: "rider-last-hand-over", title: String(localized: "Hand it over"), kind: .stop, work: 0,
                           outcome: String(localized: "Another rider takes it, and earns it."),
                           why: HealthLine(text: String(localized: "Limit time in the heat, and recover somewhere cool."), source: .recommendations))
                ]),
            emergencyOpening: String(localized: "At the pickup point, Arjun is slurring and giving odd answers. Arjun doesn't know where you are.")
        )
    }
}
