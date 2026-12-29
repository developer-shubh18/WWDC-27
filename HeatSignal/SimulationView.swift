import SwiftUI
import Charts
import SwiftData

struct SimulationView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var session: SimulationSession
    private var model: SimulationViewModel { session.model }
    private var saved: Bool { session.canLeaveWithoutDiscard }
    @State private var confirmExit = false
    @Environment(GuidanceService.self) private var guidance
    @State private var pendingExit = false

    init(configuration: ScenarioConfiguration, repository: any SessionPersisting) {
        _session = State(initialValue: SimulationSession(configuration: configuration, repository: repository))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if model.isComplete {
                    SimulationSummaryView(events: model.events) {
                        if saved { replay() } else { pendingExit = false; confirmExit = true }
                    }
                    Surface {
                        if saved {
                            Label("Saved to Progress", systemImage: "checkmark.circle")
                        } else {
                            Text(session.saveState == .failed ? "Your shift couldn’t be saved. Try again before leaving." : "Saving your shift…")
                            Button("Retry save", action: session.save)
                        }
                    }
                } else {
                    ExposureStatusView(category: model.category, minute: model.elapsedMinutes,
                                       duration: model.configuration.durationMinutes)
                    Surface {
                        Text("What’s your next move?").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        Text("Each choice advances the practice shift by 30 minutes. This is not a recommended break schedule.")
                            .font(.subheadline).foregroundStyle(.secondary)
                        ForEach(WorkDecision.allCases) { decision in
                            Button {
                                guard session.decide(decision) else { return }
                                guidance.announce(category: model.category, text: model.category.title + ". " + decision.explanation)
                            } label: {
                                Label(LocalizedStringKey(decision.title), systemImage: decision.symbol)
                                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
                GuidanceControls(text: model.category.title + ". " + (model.events.last?.explanation ?? ""))
                ExposureTimelineView(events: model.events)
                EducationalNote()
            }
            .frame(maxWidth: 680)
            .padding(20)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(model.isComplete ? "Shift reflection" : "Practice shift")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(model.isComplete ? "Done" : "Close") {
                    if saved { dismiss() } else { pendingExit = true; confirmExit = true }
                }
            }
        }
        .confirmationDialog("Leave this practice shift?", isPresented: $confirmExit, titleVisibility: .visible) {
            Button("Discard unsaved shift", role: .destructive) {
                if pendingExit { dismiss() } else { replay(discardUnsaved: true) }
            }
        } message: {
            Text("This shift has not been saved. Discarding it removes this practice session.")
        }
        .interactiveDismissDisabled(!saved)
        .onAppear { guidance.play(category: model.category) }
        .onDisappear { guidance.stop() }
    }

    private func replay(discardUnsaved: Bool = false) {
        guard session.restart(discardUnsaved: discardUnsaved) else { return }
        guidance.stop()
        guidance.play(category: model.category)
    }
}

struct ExposureStatusView: View {
    let category: ExposureCategory
    let minute: Int
    let duration: Int

    var body: some View {
        Surface {
            Label("ILLUSTRATIVE EXPOSURE", systemImage: "sun.max")
                .font(.caption.bold()).foregroundStyle(.secondary)
            Label(LocalizedStringKey(category.title), systemImage: category.symbol)
                .font(.largeTitle.bold())
                .foregroundStyle(HeatStyle.color(for: category))
                .fixedSize(horizontal: false, vertical: true)
            Text(HapticCue(category: category).label).font(.subheadline)
            Text("The category describes this scenario, not your health or a safe limit for work.")
                .foregroundStyle(.secondary)
            ProgressView(value: Double(minute), total: Double(duration))
                .tint(HeatStyle.color(for: category))
                .accessibilityLabel("Simulated shift progress")
                .accessibilityValue("\(minute) of \(duration) minutes")
            Text("\(minute) of \(duration) simulated minutes")
                .font(.subheadline.monospacedDigit())
        }
    }
}

struct ExposureTimelineView: View {
    let events: [SimulationEvent]

    var body: some View {
        Surface {
            Text("Your exposure story").font(.title2.bold())
            Text("Illustrative points • not a clinical measurement")
                .font(.caption).foregroundStyle(.secondary)
            Chart(events) { event in
                LineMark(x: .value("Minutes", event.minute), y: .value("Illustrative points", event.score))
                    .foregroundStyle(HeatStyle.accent)
                PointMark(x: .value("Minutes", event.minute), y: .value("Illustrative points", event.score))
                    .foregroundStyle(HeatStyle.color(for: event.category))
            }
            .chartYScale(domain: 0...100)
            .chartXScale(domain: 0...max(30, events.last?.minute ?? 30))
            .chartXAxisLabel("Simulated minutes")
            .frame(height: 180)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Illustrative exposure timeline")
            .accessibilityValue("Starts at \(Int(events.first?.score ?? 0)) points and ends at \(Int(events.last?.score ?? 0)) points. Every event is described below.")
            ForEach(events.reversed()) { event in
                VStack(alignment: .leading, spacing: 6) {
                    Text("\(event.minute) min · \(event.title)").font(.headline)
                    Label(LocalizedStringKey(event.category.title), systemImage: event.category.symbol)
                        .font(.subheadline)
                    Text(LocalizedStringKey(event.explanation))
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
                if event.id != events.first?.id { Divider() }
            }
        }
    }
}

struct SimulationSummaryView: View {
    let events: [SimulationEvent]
    let restart: () -> Void

    var body: some View {
        Surface {
            Label("Practice complete", systemImage: "checkmark.circle")
                .font(.headline).foregroundStyle(HeatStyle.accent)
            Text("Small choices.\nA different workday.")
                .font(.largeTitle.bold())
            Text("You explored \(max(0, events.count - 1)) decisions. Compare the changes below, then replay to try another approach.")
                .foregroundStyle(.secondary)
            Text("Finishing a simulation does not mean a real shift is safe. The points are teaching aids, not personal guidance.")
                .font(.footnote).foregroundStyle(.secondary)
            Button("Replay this scenario", systemImage: "arrow.counterclockwise", action: restart)
                .buttonStyle(.borderedProminent)
                    .tint(HeatStyle.buttonFill)
                    .foregroundStyle(.white)
                .controlSize(.large)
        }
    }
}
