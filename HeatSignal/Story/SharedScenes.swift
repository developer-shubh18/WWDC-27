import Foundation

/// Scenes every job shares, so the safety wording is written and checked once.
nonisolated enum SharedScenes {
    static func comfortable(id: String, pushWork: Int, breakWork: Int) -> Situation {
        Situation(
            id: id, minute: 240,
            text: String(localized: "A moment to check in with yourself. You are warm but comfortable."),
            choices: [
                Choice(id: id + "-push", title: String(localized: "Work on"), kind: .push, work: pushWork,
                       outcome: String(localized: "You keep up a steady pace."),
                       why: HealthLine(text: String(localized: "Keep checking on yourself and each other."), source: .recommendations)),
                Choice(id: id + "-breaks", title: String(localized: "Short break, then carry on"), kind: .breaks, work: breakWork,
                       outcome: String(localized: "You rest in the shade, then start again."),
                       why: HealthLine(text: String(localized: "Breaks should last long enough to recover from the heat."), source: .waterRestShade))
            ])
    }

    static func uncomfortable(id: String, pushWork: Int, waterWork: Int, breakWork: Int) -> Situation {
        Situation(
            id: id, minute: 240,
            text: String(localized: "A moment to check in with yourself. The heat is uncomfortable, and you keep looking for shade."),
            choices: [
                Choice(id: id + "-push", title: String(localized: "Push on"), kind: .push, work: pushWork,
                       outcome: String(localized: "More done, with no let-up from the heat."),
                       why: HealthLine(text: String(localized: "In hot conditions, skipping breaks is not safe."), source: .waterRestShade)),
                Choice(id: id + "-water", title: String(localized: "Drink and carry on"), kind: .water, work: waterWork,
                       outcome: String(localized: "The drink helps, but you are still in the heat."),
                       why: HealthLine(text: String(localized: "Water matters, but you still need rest breaks."), source: .waterRestShade)),
                Choice(id: id + "-breaks", title: String(localized: "Cool off, then carry on"), kind: .breaks, work: breakWork,
                       outcome: String(localized: "You sit somewhere cool for a while, then start again."),
                       why: HealthLine(text: String(localized: "Take a break when the heat feels uncomfortable."), source: .recommendations))
            ])
    }

    /// Signs of heat exhaustion. A short rest followed by more work is never offered here.
    static func warningSigns(minute: Int, coworker: String, work: Int) -> Situation {
        Situation(
            id: "warning-\(minute)", minute: minute,
            text: String(localized: "Something is wrong. Your head aches, and you feel sick and dizzy."),
            choices: [
                Choice(id: "warning-\(minute)-stop", title: String(localized: "Stop work and get checked"), kind: .stop, work: 0,
                       outcome: String(localized: "\(coworker) goes with you, and a health worker sees you."),
                       why: HealthLine(text: String(localized: "These are signs of heat exhaustion. Stop, cool down and get medical care."), source: .illnesses)),
                Choice(id: "warning-\(minute)-push", title: String(localized: "Carry on"), kind: .push, work: work,
                       outcome: String(localized: "You get more done. The signs are still there."),
                       why: HealthLine(text: String(localized: "These are signs of heat exhaustion. They mean stop and get medical care."), source: .illnesses))
            ])
    }

    static var emergency: [EmergencyDecision] {
        [
            EmergencyDecision(question: String(localized: "What do you do first?"), choices: [
                EmergencyChoice(id: "first-rest", title: String(localized: "Let them lie down for a while"), isRight: false,
                                reply: HealthLine(text: String(localized: "Don't wait. Confusion and slurred speech can mean heat stroke. Call first."), source: .illnesses)),
                EmergencyChoice(id: "first-call", title: String(localized: "Call emergency services"), isRight: true,
                                reply: HealthLine(text: String(localized: "Yes. Confusion and slurred speech in the heat need emergency help at once."), source: .illnesses)),
                EmergencyChoice(id: "first-drink", title: String(localized: "Give them a drink"), isRight: false,
                                reply: HealthLine(text: String(localized: "Give nothing to drink. This may be heat stroke. Call first."), source: .heatIllnessSheet))
            ]),
            EmergencyDecision(question: String(localized: "Help is coming. What now?"), choices: [
                EmergencyChoice(id: "now-cool", title: String(localized: "Cool them down in the shade"), isRight: true,
                                reply: HealthLine(text: String(localized: "Yes. Take off outer clothing, put cold wet cloths on their skin, and fan them."), source: .firstAid)),
                EmergencyChoice(id: "now-wait", title: String(localized: "Wait for the ambulance"), isRight: false,
                                reply: HealthLine(text: String(localized: "Cooling can't wait. Start before help arrives."), source: .firstAid)),
                EmergencyChoice(id: "now-walk", title: String(localized: "Walk them to a clinic"), isRight: false,
                                reply: HealthLine(text: String(localized: "Help is coming to you. Move them into shade and cool them there."), source: .illnesses))
            ]),
            EmergencyDecision(question: String(localized: "They are cooler, but still confused."), choices: [
                EmergencyChoice(id: "then-fetch", title: String(localized: "Go and find someone else"), isRight: false,
                                reply: HealthLine(text: String(localized: "Stay. Never leave someone with heat illness alone."), source: .firstAid)),
                EmergencyChoice(id: "then-work", title: String(localized: "Get back to work"), isRight: false,
                                reply: HealthLine(text: String(localized: "Not yet. Stay with them until emergency help arrives."), source: .illnesses)),
                EmergencyChoice(id: "then-stay", title: String(localized: "Stay until help takes over"), isRight: true,
                                reply: HealthLine(text: String(localized: "Yes. Someone with heat illness should never be left alone."), source: .firstAid))
            ])
        ]
    }
}
