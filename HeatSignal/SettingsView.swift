import SwiftUI

struct SettingsView: View {
    let showWelcome: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(GuidanceService.self) private var guidance
    @AppStorage("audioEnabled") private var audioEnabled = false
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("usesFahrenheit") private var usesFahrenheit = false

    var body: some View {
        Form {
            Section("Your preferences") {
                Toggle("Spoken guidance", isOn: $audioEnabled)
                Toggle("Haptic cues", isOn: $hapticsEnabled)
                Toggle("Use Fahrenheit", isOn: $usesFahrenheit)
            }
            Section("Try the feedback") {
                Button("Hear a sample") { guidance.speak(String(localized: "Heat Signal. Practice heat-safety decisions before your next shift.")) }
                    .disabled(!audioEnabled)
                ForEach(HapticCue.allCases) { cue in
                    Button {
                        let category: ExposureCategory = cue == .lower ? .lower : cue == .elevated ? .elevated : .high
                        guidance.play(category: category, emergency: cue == .emergency)
                    } label: {
                        Text(cue.label)
                    }
                    .disabled(!hapticsEnabled)
                    .accessibilityIdentifier("hapticSample\(cue.rawValue)")
                }
                Button("Stop feedback") { guidance.stop() }
                if let message = guidance.hapticMessage { Text(message).font(.footnote) }
                Button("Stop audio") { guidance.stopSpeech() }
                    .disabled(!guidance.isSpeaking)
                if let message = guidance.audioMessage { Text(message).font(.footnote) }
            }
            Section {
                Button("Show welcome screen") {
                    dismiss()
                    showWelcome()
                }
            }
            Section {
                Text("Audio uses an English system voice. Voice availability depends on your device. Text is always available. Haptic cues depend on hardware and system settings.")
                Text("No account, tracking, location access or cloud sync. Simulation history stays on this device.")
            }
        }
        .navigationTitle("Settings")
        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        .onChange(of: audioEnabled) { _, enabled in if !enabled { guidance.stopSpeech() } }
        .onChange(of: hapticsEnabled) { _, enabled in if !enabled { guidance.stopHaptics() } }
        .onDisappear { guidance.stop() }
    }
}

struct GuidanceControls: View {
    let text: String
    @Environment(GuidanceService.self) private var guidance
    @AppStorage("audioEnabled") private var audioEnabled = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle("Spoken guidance", isOn: $audioEnabled)
                .font(.subheadline)
            if audioEnabled {
                Button(guidance.isSpeaking ? "Stop reading" : "Read aloud",
                       systemImage: guidance.isSpeaking ? "stop.circle" : "speaker.wave.2") {
                    if guidance.isSpeaking { guidance.stopSpeech() } else { guidance.speak(text) }
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }
            if let message = guidance.hapticMessage {
                Text(message).font(.footnote).foregroundStyle(.secondary)
            }
            if let message = guidance.audioMessage {
                Text(message).font(.footnote).foregroundStyle(.secondary)
            }
        }
        .onChange(of: audioEnabled) { _, enabled in if !enabled { guidance.stopSpeech() } }
        .onDisappear { guidance.stopSpeech() }
    }
}
