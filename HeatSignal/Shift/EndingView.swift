import SwiftUI

struct EndingView: View {
    let session: ShiftSession
    let focus: AccessibilityFocusState<Bool>.Binding
    let replay: () -> Void
    let leave: (ShiftExit) -> Void

    private var run: ShiftRun { session.run }

    var body: some View {
        let comparison = DayComparison(story: run.story, configuration: run.configuration, events: run.events)
        VStack(alignment: .leading, spacing: 16) {
            Surface {
                Text(run.story.unit.count(run.work))
                    .font(.largeTitle.bold())
                    .foregroundStyle(HeatStyle.accent)
                Text(EndingCopy.title(ending: run.ending))
                    .font(.title2.bold())
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("endingTitle")
                    .accessibilityFocused(focus)
                    // Read first, so the day's work comes next, not before.
                    .accessibilitySortPriority(1)
                Text(EndingCopy.message(ending: run.ending, highAt: run.firstHighMinute))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Surface {
                DayChart(events: run.events, comparison: comparison)
                Text(EndingCopy.cost(comparison.kind, difference: comparison.workDifference, unit: run.story.unit))
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Surface {
                Label("Signs to notice", systemImage: "eye").font(.headline)
                Text(EndingCopy.signs).fixedSize(horizontal: false, vertical: true)
            }
            saveStatus
            Button(action: replay) {
                Label("Try the day again", systemImage: "arrow.counterclockwise").frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .tint(HeatStyle.buttonFill)
            .foregroundStyle(.white)
            .accessibilityIdentifier("replayDay")
            Button { leave(.anotherJob) } label: {
                Label("Try another job", systemImage: "person.2").frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.bordered)
            Button { leave(.learn) } label: {
                Label("Learn the warning signs", systemImage: "book").frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.bordered)
            EducationalNote()
        }
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder private var saveStatus: some View {
        if session.saveState == .saved {
            Label("Saved to Progress", systemImage: "checkmark.circle").font(.subheadline)
        } else {
            Surface {
                Text("Your shift couldn’t be saved. Try again before leaving.")
                Button("Retry save", action: session.save)
            }
        }
    }
}
