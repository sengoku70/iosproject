import UIKit
import AVFoundation
import AudioToolbox

final class SoundFeedbackService: NSObject, AVSpeechSynthesizerDelegate {
    static let shared = SoundFeedbackService()

    private let synthesizer = AVSpeechSynthesizer()
    var onSpeechStateChanged: ((Bool) -> Void)?

    private override init() {
        super.init()
        synthesizer.delegate = self
    }

    private var isSoundEnabled: Bool {
        AuthService.shared.currentUser?.soundEnabled ?? true
    }

    func playCorrect() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        if isSoundEnabled {
            AudioServicesPlaySystemSound(1057) // Subtle positive system chime
        }
    }

    func playIncorrect() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
        if isSoundEnabled {
            AudioServicesPlaySystemSound(1053) // Subtle negative feedback tone
        }
    }

    func playSelectionTap() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    func toggleAudioBriefing(text: String) {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
            onSpeechStateChanged?(false)
            return
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.5
        utterance.pitchMultiplier = 1.0
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        synthesizer.speak(utterance)
        onSpeechStateChanged?(true)
    }

    func stopAudioBriefing() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
            onSpeechStateChanged?(false)
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        onSpeechStateChanged?(false)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        onSpeechStateChanged?(false)
    }
}

