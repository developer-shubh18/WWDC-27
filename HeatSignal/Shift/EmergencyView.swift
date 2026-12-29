import SwiftUI

struct EmergencyView: View {
    let run: ShiftRun
    let step: Int
    let answer: (EmergencyChoice) -> Void
    let proceed: () -> Void
    @AccessibilityFocusState private var replyFocused: Bool

    private var decision: EmergencyDecision { run.story.emergency[step] }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label(ScreenCopy.emergencyNotice, systemImage: "phone.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(HeatStyle.danger)
                .fixedSize(horizontal: false, vertical: true)
            Surface {
                Label("Emergency", systemImage: "exclamationmark.triangle.fill")
                    .font(.headline)
                    .foregroundStyle(HeatStyle.danger)
                    .accessibilityAddTraits(.isHeader)
                if step == 0 {
                    // Someone who stopped for care is never pulled out of it to help.
                    if run.ending == .stopped { Text("A few days later.").foregroundStyle(.secondary) }
                    Text(run.story.emergencyOpening)
                        .font(.title3.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(decision.question)
                    .font(step == 0 ? .headline : .title3.weight(.semibold))
                if let reply = run.emergencyReply {
                    HealthLineView(line: reply)
                        .accessibilityFocused($replyFocused)
                        .accessibilityIdentifier("emergencyReply")
                }
                if run.emergencyAnswered {
                    ContinueButton(action: proceed)
                } else {
                    ForEach(decision.choices) { choice in
                        ChoiceButton(title: choice.title) {
                            answer(choice)
                            replyFocused = true
                        }
                        .accessibilityIdentifier("emergency-\(choice.id)")
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
    }
}
