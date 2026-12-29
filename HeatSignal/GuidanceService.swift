import Foundation
import Observation
import AVFAudio
import CoreHaptics
import UIKit

@MainActor @Observable
final class GuidanceService: NSObject, AVSpeechSynthesizerDelegate {
    static let interruptionNotification = AVAudioSession.interruptionNotification
    private(set) var isSpeaking = false
    private(set) var audioMessage: LocalizedStringResource?
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let synthesizer = AVSpeechSynthesizer()
    private(set) var hapticMessage: LocalizedStringResource?
    @ObservationIgnored private let haptics: any HapticOutput

    init(defaults: UserDefaults = .standard, haptics: (any HapticOutput)? = nil) {
        self.defaults = defaults
        self.haptics = haptics ?? CoreHapticOutput()
        super.init()
        synthesizer.delegate = self
        synthesizer.usesApplicationAudioSession = false
    }

    static func pulseCount(category: ExposureCategory, emergency: Bool = false) -> Int {
        HapticCue(category: category, emergency: emergency).pulseCount
    }

    func speak(_ text: String) {
        guard defaults.bool(forKey: "audioEnabled") else { return }
        stopSpeech()
        audioMessage = nil
        guard let voice = AVSpeechSynthesisVoice(language: "en-US") else {
            audioMessage = "An English voice isn’t available on this device. All guidance is shown as text."
            return
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
        synthesizer.speak(utterance)
        isSpeaking = true
    }

    func announce(category: ExposureCategory, text: String) {
        // Speech uses a system-managed session; haptics stay independent.
        speak(text)
        play(category: category)
    }

    /// Repeating a cue for an unchanged category would only be noise.
    func playChange(from old: ExposureCategory, to new: ExposureCategory) {
        if old != new { play(category: new) }
    }

    func play(category: ExposureCategory, emergency: Bool = false) {
        guard defaults.object(forKey: "hapticsEnabled") as? Bool ?? true else { return }
        let cue = HapticCue(category: category, emergency: emergency)
        hapticMessage = nil
        do {
            try haptics.play(cue)
        } catch {
            hapticMessage = "Custom haptics aren’t available. Follow the on-screen guidance."
        }
    }

    func stopSpeech() {
        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
    }

    func stop() {
        stopSpeech()
        stopHaptics()
    }

    func stopHaptics() {
        haptics.stop()
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor [weak self] in
            guard let self, !self.synthesizer.isSpeaking else { return }
            self.isSpeaking = false
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor [weak self] in
            guard let self, !self.synthesizer.isSpeaking else { return }
            self.isSpeaking = false
        }
    }

}

enum HapticCue: Int, CaseIterable, Identifiable {
    case lower = 1, elevated, high, emergency

    var id: Int { rawValue }
    var pulseCount: Int { rawValue }
    var intensity: Float { self == .lower ? 0.35 : 0.75 }
    var label: LocalizedStringResource {
        switch self {
        case .lower: "Lower exposure · one gentle pulse"
        case .elevated: "Elevated exposure · two pulses"
        case .high: "High exposure · three pulses"
        case .emergency: "Emergency learning · four pulses"
        }
    }

    init(category: ExposureCategory, emergency: Bool = false) {
        if emergency { self = .emergency }
        else {
            switch category {
            case .lower: self = .lower
            case .elevated: self = .elevated
            case .high: self = .high
            }
        }
    }
}

@MainActor
protocol HapticOutput {
    func play(_ cue: HapticCue) throws
    func stop()
}

@MainActor
final class CoreHapticOutput: HapticOutput {
    private var engine: CHHapticEngine?
    private var player: (any CHHapticPatternPlayer)?
    private var generation = UUID()

    func play(_ cue: HapticCue) throws {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            throw CocoaError(.featureUnsupported)
        }
        do {
            if engine == nil {
                let newEngine = try CHHapticEngine()
                let token = UUID()
                generation = token
                newEngine.isAutoShutdownEnabled = true
                newEngine.playsHapticsOnly = true
                // Ignore late callbacks from an engine that has already been replaced.
                newEngine.resetHandler = { [weak self] in
                    Task { @MainActor in
                        guard let self, self.generation == token else { return }
                        self.stop()
                    }
                }
                // External stops do not replay alerts. Every explicit play starts
                // the engine again and replaces its player. Avoid queuing a stop
                // here: a delayed idle callback could stop a newer cue.
                engine = newEngine
            }
            guard let engine else { return }
            try engine.start()
            try? player?.stop(atTime: CHHapticTimeImmediate)
            let events = (0..<cue.pulseCount).map { index in
                CHHapticEvent(eventType: .hapticTransient, parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: cue.intensity),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
                ], relativeTime: Double(index) * 0.22)
            }
            let pattern = try CHHapticPattern(events: events, parameters: [])
            player = try engine.makePlayer(with: pattern)
            try player?.start(atTime: CHHapticTimeImmediate)
        } catch {
            stop()
            throw error
        }
    }

    func stop() {
        generation = UUID()
        try? player?.stop(atTime: CHHapticTimeImmediate)
        player = nil
        engine?.stop(completionHandler: nil)
        engine = nil
    }
}
