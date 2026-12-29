import SwiftUI

struct EmergencyView: View {
    let run: ShiftRun
    let step: Int
    let focus: AccessibilityFocusState<Bool>.Binding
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
                        .accessibilityFocused(focus)
                    Text(decision.question).font(.headline)
                } else {
                    Text(decision.question)
                        .font(.title3.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityFocused(focus)
                }
                if let reply = run.emergencyReply {
                    HealthLineView(line: reply)
                        .accessibilityFocused($replyFocused)
                        .accessibilityIdentifier("emergencyReply")
                }
                if run.emergencyAnswered {
                    ContinueButton(action: proceed)
                } else {
                    ForEach(decision.choices) { choice in
                        ChoiceButton(title: choice.title) { answer(choice) }
                        .accessibilityIdentifier("emergency-\(choice.id)")
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .onChange(of: run.emergencyReply) { _, reply in
            replyFocused = false
            guard reply != nil else { return }
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(150))
                replyFocused = true
            }
        }
    }
}
