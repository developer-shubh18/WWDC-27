import SwiftUI

struct SituationCard: View {
    let run: ShiftRun
    let focus: AccessibilityFocusState<Bool>.Binding
    let choose: (Choice) -> Void

    var body: some View {
        Surface {
            ShiftStatus(run: run)
            Text(run.situation.text)
                .font(.title3.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityFocused(focus)
            ForEach(run.situation.choices) { choice in
                ChoiceButton(title: choice.title) { choose(choice) }
                    .accessibilityIdentifier("choice-\(choice.id)")
            }
        }
        .accessibilityElement(children: .contain)
    }
}

struct OutcomeCard: View {
    let run: ShiftRun
    let choice: Choice
    let focus: AccessibilityFocusState<Bool>.Binding
    let proceed: () -> Void

    var body: some View {
        Surface {
            ShiftStatus(run: run)
            Text(choice.outcome)
                .font(.title3.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("outcomeText")
                .accessibilityFocused(focus)
                // Read first, so the new exposure and work come next, not before.
                .accessibilitySortPriority(1)
            Label(choice.work == 0 ? String(localized: "No work gained") : "+" + run.story.unit.count(choice.work),
                  systemImage: choice.work == 0 ? "minus.circle" : "plus.circle")
                .font(.subheadline)
            HealthLineView(line: choice.why)
            ContinueButton(action: proceed)
        }
        .accessibilityElement(children: .contain)
    }
}

/// Exposure in words, symbol and bar, with the day's work beside it.
struct ShiftStatus: View {
    let run: ShiftRun
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout())
        VStack(alignment: .leading, spacing: 8) {
            layout {
                Label(run.category.title, systemImage: run.category.symbol)
                    .font(.headline)
                    .foregroundStyle(HeatStyle.color(for: run.category))
                if !dynamicTypeSize.isAccessibilitySize { Spacer() }
                Text(run.story.unit.count(run.work)).font(.headline.monospacedDigit())
            }
            ProgressView(value: run.exposure, total: 100)
                .tint(HeatStyle.color(for: run.category))
                .animation(reduceMotion ? nil : .easeOut(duration: 0.6), value: run.exposure)
                .accessibilityHidden(true)
            Text("Illustrative exposure").font(.caption).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

struct HealthLineView: View {
    let line: HealthLine

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 4) {
                Text(line.text)
                Text(line.source.agency).font(.caption).foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: "cross.case").foregroundStyle(HeatStyle.accent)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

struct ChoiceButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.body.weight(.medium))
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.roundedRectangle(radius: 16))
    }
}

struct ContinueButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Continue").frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .tint(HeatStyle.buttonFill)
        .foregroundStyle(.white)
        .accessibilityIdentifier("continueShift")
    }
}
