import SwiftUI

struct ShiftView: View {
    private enum Focus: Hashable { case text, reply }

    @State private var session: ShiftSession
    @State private var pendingExit: ShiftExit?
    @State private var confirmDiscard = false
    @State private var scroll = ScrollPosition(edge: .top)
    @AccessibilityFocusState private var focus: Focus?
    @Environment(GuidanceService.self) private var guidance
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @AppStorage("audioEnabled") private var audioEnabled = false
    @AppStorage("usesFahrenheit") private var usesFahrenheit = false
    private let leave: (ShiftExit) -> Void

    private var run: ShiftRun { session.run }

    init(story: Story, configuration: ScenarioConfiguration, repository: any SessionPersisting,
         leave: @escaping (ShiftExit) -> Void) {
        _session = State(initialValue: ShiftSession(story: story, configuration: configuration, repository: repository))
        self.leave = leave
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if run.phase != .ending { header }
                content
                if let message = guidance.audioMessage, audioEnabled {
                    Text(message).font(.footnote).foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: 680)
            .padding(20)
            .frame(maxWidth: .infinity)
        }
        .scrollPosition($scroll)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(run.story.scenario.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbar }
        .confirmationDialog("Leave this shift?", isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button("Discard this shift", role: .destructive) { discard() }
        } message: {
            Text("This shift has not been saved. Leaving removes it.")
        }
        .interactiveDismissDisabled(!session.canLeaveWithoutDiscard)
        .onAppear {
            guidance.play(category: run.category)
            guidance.speak(spokenText)
        }
        .onChange(of: run.phase) { old, new in phaseChanged(from: old, to: new) }
        .onDisappear { guidance.stop() }
    }

    @ViewBuilder private var content: some View {
        switch run.phase {
        case .situation:
            SituationCard(run: run, choose: choose)
                .accessibilityFocused($focus, equals: .text)
        case .outcome:
            if let choice = run.lastChoice {
                OutcomeCard(run: run, choice: choice, proceed: session.proceed)
                    .accessibilityFocused($focus, equals: .text)
            }
        case .coolingDown:
            Surface {
                Text("Cooling down").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                Text(run.events.last?.explanation ?? "")
                ContinueButton(action: session.proceed)
            }
            .accessibilityFocused($focus, equals: .text)
        case .emergency(let step):
            EmergencyView(run: run, step: step, answer: answer, proceed: session.proceed)
                .accessibilityFocused($focus, equals: .text)
        case .ending:
            EndingView(session: session, replay: { request(nil) }, leave: { request($0) })
                .accessibilityFocused($focus, equals: .text)
        }
    }

    private var header: some View {
        SkyScene(minute: Double(run.minute), exposure: run.exposure, scenario: run.story.scenario)
            .animation(reduceMotion ? nil : .easeInOut(duration: 1.6), value: run.minute)
            .frame(height: dynamicTypeSize.isAccessibilitySize ? 60 : 170)
            .overlay(alignment: .bottomLeading) {
                if !dynamicTypeSize.isAccessibilitySize { clock.padding(12) }
            }
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .safeAreaInset(edge: .bottom, alignment: .leading) {
                if dynamicTypeSize.isAccessibilitySize { clock }
            }
    }

    private var clock: some View {
        let temperature = StoryClock.temperature(peak: run.configuration.temperatureCelsius, minute: run.minute)
        return Text("\(StoryClock.time(minute: run.minute).formatted(date: .omitted, time: .shortened)) · \(TemperatureText.string(celsius: temperature, fahrenheit: usesFahrenheit))")
            .font(.headline.monospacedDigit())
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color(.secondarySystemGroupedBackground), in: Capsule())
    }

    @ToolbarContentBuilder private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(run.phase == .ending ? "Done" : "Close") { request(.close) }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                audioEnabled.toggle()
                if audioEnabled { guidance.speak(spokenText) } else { guidance.stopSpeech() }
            } label: {
                Label("Spoken guidance", systemImage: audioEnabled ? "speaker.wave.2.fill" : "speaker.slash")
            }
            .accessibilityValue(audioEnabled ? "On" : "Off")
        }
    }

    private var spokenText: String {
        switch run.phase {
        case .situation:
            ([run.situation.text] + run.situation.choices.map(\.title)).joined(separator: " ")
        case .outcome:
            run.events.last?.explanation ?? ""
        case .coolingDown:
            run.events.last?.explanation ?? ""
        case .emergency(let step):
            ((step == 0 ? [run.story.emergencyOpening] : []) + [run.story.emergency[step].question]
                + run.story.emergency[step].choices.map(\.title)).joined(separator: " ")
        case .ending:
            EndingCopy.title(ending: run.ending) + " " + EndingCopy.message(ending: run.ending, reachedHigh: run.reachedHigh)
        }
    }

    private func choose(_ choice: Choice) {
        let before = run.category
        guard run.choose(choice) else { return }
        guidance.playChange(from: before, to: run.category)
    }

    private func answer(_ choice: EmergencyChoice) {
        run.answer(choice)
        if let reply = run.emergencyReply { guidance.speak(reply.text) }
    }

    private func phaseChanged(from old: ShiftRun.Phase, to new: ShiftRun.Phase) {
        if new == .emergency(0) { guidance.play(category: .high, emergency: true) }
        guidance.speak(spokenText)
        if reduceMotion {
            scroll.scrollTo(edge: .top)
        } else {
            withAnimation { scroll.scrollTo(edge: .top) }
        }
        focus = nil
        // The new card has to exist before VoiceOver can move to it.
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(150))
            focus = .text
        }
    }

    /// `nil` asks to play the day again.
    private func request(_ exit: ShiftExit?) {
        pendingExit = exit
        guard session.canLeaveWithoutDiscard else {
            confirmDiscard = true
            return
        }
        if let exit { leave(exit) } else { session.restart() }
    }

    private func discard() {
        if let pendingExit { leave(pendingExit) } else { session.restart(discardUnsaved: true) }
    }
}
