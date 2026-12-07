import Foundation
import Observation
import AVFAudio
import CoreHaptics
import UIKit

@MainActor @Observable
final class GuidanceService: NSObject, AVSpeechSynthesizerDelegate {
    static let interruptionNotification = AVAudioSession.interruptionNotification
    private(set) var isSpeaking = false
    private(set) var audioMessage: String?
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let synthesizer = AVSpeechSynthesizer()
    @ObservationIgnored private var engine: CHHapticEngine?
    @ObservationIgnored private var player: (any CHHapticPatternPlayer)?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        super.init()
        synthesizer.delegate = self
    }

    static func pulseCount(category: ExposureCategory, emergency: Bool = false) -> Int {
        emergency ? 4 : category.rawValue + 1
    }

    func speak(_ text: String) {
        guard defaults.bool(forKey: "audioEnabled") else { return }
        stopSpeech()
        audioMessage = nil
        guard let voice = AVSpeechSynthesisVoice(language: "en-US") else {
            audioMessage = "An English voice isn’t available on this device. All guidance is shown as text."
            return
        }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
            try AVAudioSession.sharedInstance().setActive(true)
            let utterance = AVSpeechUtterance(string: text)
            utterance.voice = voice
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
            synthesizer.speak(utterance)
            isSpeaking = true
        } catch {
            audioMessage = "Audio couldn’t start. You can still read all guidance."
        }
    }

    func play(category: ExposureCategory, emergency: Bool = false) {
        guard defaults.object(forKey: "hapticsEnabled") as? Bool ?? true else { return }
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            UINotificationFeedbackGenerator().notificationOccurred(emergency || category == .high ? .warning : .success)
            return
        }
        do {
            if engine == nil {
                let newEngine = try CHHapticEngine()
                newEngine.isAutoShutdownEnabled = true
                newEngine.resetHandler = { [weak self] in
                    Task { @MainActor in self?.engine = nil; self?.player = nil }
                }
                newEngine.stoppedHandler = { [weak self] _ in
                    Task { @MainActor in self?.player = nil }
                }
                engine = newEngine
            }
            guard let engine else { return }
            try engine.start()
            try player?.stop(atTime: CHHapticTimeImmediate)
            let events = (0..<Self.pulseCount(category: category, emergency: emergency)).map { index in
                CHHapticEvent(eventType: .hapticTransient, parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: category == .lower && !emergency ? 0.35 : 0.75),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
                ], relativeTime: Double(index) * 0.22)
            }
            let pattern = try CHHapticPattern(events: events, parameters: [])
            player = try engine.makePlayer(with: pattern)
            try player?.start(atTime: CHHapticTimeImmediate)
        } catch {
            engine = nil
            player = nil
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        }
    }

    func stopSpeech() {
        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func stop() {
        stopSpeech()
        stopHaptics()
    }

    func stopHaptics() {
        try? player?.stop(atTime: CHHapticTimeImmediate)
        engine?.stop(completionHandler: nil)
        player = nil
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor [weak self] in
            guard let self, !self.synthesizer.isSpeaking else { return }
            self.isSpeaking = false
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }
}
