import SwiftUI

struct LearningCard: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let text: String

    static let lessons: [LearningCard] = [
        LearningCard(id: "water", title: String(localized: "Make water easy to reach"), symbol: "drop",
                     text: String(localized: "Drink regularly during hot work rather than waiting for thirst. Keep drinking water nearby. Longer periods of sweating may also require electrolyte replacement.")),
        LearningCard(id: "rest", title: String(localized: "Plan time to recover"), symbol: "tree",
                     text: String(localized: "Rest in shade or a cooler place. Hotter conditions and harder work can require longer, more frequent breaks. A simulation cannot set your personal work–rest schedule.")),
        LearningCard(id: "signs", title: String(localized: "Notice changes early"), symbol: "person.crop.circle.badge.exclamationmark",
                     text: String(localized: "Headache, nausea, dizziness, weakness and heavy sweating can be signs of heat exhaustion. Stop work, move to a cool place and seek medical evaluation. Have someone stay with you."))
    ]
}

struct LearnView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Surface {
                    Text("A few things worth knowing.").font(.largeTitle.bold())
                    Text("Practical heat-safety learning for the workday ahead.")
                        .foregroundStyle(.secondary)
                    NavigationLink {
                        EmergencyLearningView()
                    } label: {
                        Label("Emergency response", systemImage: "cross.case")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(HeatStyle.buttonFill)
                    .foregroundStyle(.white)
                    .accessibilityIdentifier("emergencyResponse")
                }
                ForEach(LearningCard.lessons) { lesson in
                    LearningCardView(lesson: lesson)
                }
                LearningSourcesView()
            }
            .frame(maxWidth: 680).padding(20).frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Learn")
    }
}

struct LearningCardView: View {
    let lesson: LearningCard
    var body: some View {
        Surface {
            Label(LocalizedStringKey(lesson.title), systemImage: lesson.symbol).font(.title2.bold()).accessibilityAddTraits(.isHeader)
            Text(LocalizedStringKey(lesson.text)).foregroundStyle(.secondary)
            GuidanceControls(text: lesson.title + ". " + lesson.text)
        }
    }
}

struct EmergencyStep: Identifiable {
    let id: Int
    let title: String
    let text: String

    static let steps = [
        EmergencyStep(id: 1, title: String(localized: "Call for emergency help"),
                      text: String(localized: "Confusion, seizures or loss of consciousness during heat exposure can signal heat stroke. Call local emergency services immediately. Sweating does not rule it out.")),
        EmergencyStep(id: 2, title: String(localized: "Start cooling now"),
                      text: String(localized: "Move the person to a cooler or shaded place, remove outer clothing, wet their skin and fan them. Apply cold wet cloths while help is coming.")),
        EmergencyStep(id: 3, title: String(localized: "Stay with them"),
                      text: String(localized: "Follow the emergency dispatcher’s instructions. Do not give them anything to drink."))
    ]
    static var spokenText: String {
        steps.map { $0.title + ". " + $0.text }.joined(separator: " ")
    }
}

struct EmergencyLearningView: View {
    @Environment(GuidanceService.self) private var guidance
    @AppStorage("emergencyLearningReviewed") private var reviewed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Surface {
                    Label("Act immediately", systemImage: "exclamationmark.triangle.fill")
                        .font(.title.bold()).foregroundStyle(HeatStyle.danger)
                    Text("If this is happening now, call your local emergency number. Do not wait to finish this walkthrough.")
                        .font(.headline)
                    Text("Heat Signal cannot place an emergency call or detect an emergency.")
                        .font(.footnote).foregroundStyle(.secondary)
                    Text(HapticCue.emergency.label).font(.subheadline)
                    GuidanceControls(text: EmergencyStep.spokenText)
                }
                ForEach(EmergencyStep.steps) { step in
                    Surface {
                        Text("Step \(step.id)").font(.caption.bold()).foregroundStyle(.secondary)
                        Text(LocalizedStringKey(step.title)).font(.title2.bold())
                        Text(LocalizedStringKey(step.text))
                    }
                }
                Surface {
                    Text("Learning check-in").font(.headline)
                    Text("Emergency help and cooling go together. Reading these steps does not replace first-aid training.")
                        .foregroundStyle(.secondary)
                    Button(reviewed ? "Reviewed · read again anytime" : "Mark as reviewed",
                           systemImage: reviewed ? "checkmark.circle.fill" : "checkmark.circle") {
                        reviewed = true
                    }
                    .buttonStyle(.bordered)
                    .disabled(reviewed)
                }
                LearningSourcesView()
            }
            .frame(maxWidth: 680).padding(20).frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Emergency response")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { guidance.play(category: .high, emergency: true) }
        .onDisappear { guidance.stop() }
    }
}

struct LearningSourcesView: View {
    var body: some View {
        Surface {
            Label("Sources & context", systemImage: "text.book.closed").font(.headline)
            Text("Content checked against these public-health sources on 29 December 2026. Learning text is available offline; source websites require internet.")
                .font(.footnote).foregroundStyle(.secondary)
            if let url = URL(string: "https://www.cdc.gov/niosh/heat-stress/about/illnesses.html") {
                Link("CDC / NIOSH · Heat-related illnesses", destination: url)
            }
            if let url = URL(string: "https://www.osha.gov/heat-exposure/water-rest-shade") {
                Link("OSHA · Water, rest and shade", destination: url)
            }
            if let url = URL(string: "https://www.cdc.gov/extreme-heat/media/pdf/Heat_Related_Illness.pdf") {
                Link("CDC · What to look for and what to do", destination: url)
            }
            Text("Educational information, not a diagnosis or individual clearance to work.")
                .font(.footnote).foregroundStyle(.secondary)
        }
    }
}
