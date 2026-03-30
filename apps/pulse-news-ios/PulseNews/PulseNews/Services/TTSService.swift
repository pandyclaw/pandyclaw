import AVFoundation
import Combine

/// Text-to-speech service using AVSpeechSynthesizer (free, built-in)
final class TTSService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    static let shared = TTSService()

    private let synthesizer = AVSpeechSynthesizer()

    @Published var isPlaying = false
    @Published var speed: Double = 1.0

    private override init() {
        super.init()
        synthesizer.delegate = self
        speed = PreferencesService.shared.ttsSpeed
    }

    func speak(_ text: String) {
        stop()
        // Configure audio session for playback so TTS works even when
        // the ringer switch is muted and doesn't conflict with other audio
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // Non-fatal: proceed anyway — may not play over silent mode
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = preferredVoice()
        utterance.rate = rateForSpeed(speed)
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0

        synthesizer.speak(utterance)
        isPlaying = true
    }

    func togglePlayPause() {
        if synthesizer.isSpeaking {
            if synthesizer.isPaused {
                synthesizer.continueSpeaking()
                isPlaying = true
            } else {
                synthesizer.pauseSpeaking(at: .word)
                isPlaying = false
            }
        }
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        isPlaying = false
    }

    func cycleSpeed() {
        switch speed {
        case 1.0: speed = 1.5
        case 1.5: speed = 2.0
        default: speed = 1.0
        }
        PreferencesService.shared.ttsSpeed = speed
    }

    // MARK: - Private

    private func preferredVoice() -> AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.hasPrefix("en") }

        // Prefer enhanced/premium voices
        if let enhanced = voices.first(where: { $0.quality == .enhanced }) {
            return enhanced
        }
        return AVSpeechSynthesisVoice(language: "en-US")
    }

    private func rateForSpeed(_ speed: Double) -> Float {
        switch speed {
        case 1.5: return AVSpeechUtteranceDefaultSpeechRate * 1.3
        case 2.0: return AVSpeechUtteranceDefaultSpeechRate * 1.6
        default: return AVSpeechUtteranceDefaultSpeechRate
        }
    }

    // MARK: - AVSpeechSynthesizerDelegate

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isPlaying = false
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isPlaying = false
        }
    }
}
