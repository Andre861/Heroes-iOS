import AVFoundation
import Foundation

/// Which narration voice style to use.
public enum StorySpeech: Sendable {
    case english
    case patois
}

/// Narration contract so recorded audio can replace TTS without touching UI code
/// (matching Android's Narrator contract).
@MainActor
public protocol StoryNarrating: AnyObject {
    var isAvailable: Bool { get }
    var onFinished: (@MainActor () -> Void)? { get set }
    func speak(text: String, language: StorySpeech)
    func stop()
    func shutdown()
}

/// Narration built on the device's offline AVSpeechSynthesizer engine.
///
/// Why TTS instead of bundled MP3s: no multi-megabyte audio, works offline,
/// supports instant copy changes. If no usable voice exists the player degrades
/// silently and read-along captions carry the story.
@MainActor
public final class AVSpeechSynthesizerNarrator: NSObject, StoryNarrating, AVSpeechSynthesizerDelegate {
    public var onFinished: (@MainActor () -> Void)?

    private let synthesizer = AVSpeechSynthesizer()
    private weak var activeUtterance: AVSpeechUtterance?
    private var observer: NSObjectProtocol?
    private(set) var isShutdown = false

    public override init() {
        super.init()
        synthesizer.delegate = self
        observer = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] notification in
            guard let self else { return }
            guard let info = notification.userInfo,
                  let rawValue = info[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: rawValue),
                  type == .began else { return }
            Task { @MainActor in self.stop() }
        }
    }

    deinit {
        if let observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    public var isAvailable: Bool {
        !AVSpeechSynthesisVoice.speechVoices().isEmpty
    }

    public func speak(text: String, language: StorySpeech) {
        guard !isShutdown else { return }
        configureAudioSession()
        synthesizer.stopSpeaking(at: .immediate)

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = Self.resolveVoice(for: language)
        // iOS default rate is 0.5 (0.0...1.0 scale) — never pass raw 0.90.
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * (language == .patois ? 0.92 : 0.90)
        utterance.pitchMultiplier = 1.06
        activeUtterance = utterance
        synthesizer.speak(utterance)
    }

    public func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        activeUtterance = nil
    }

    public func shutdown() {
        isShutdown = true
        synthesizer.stopSpeaking(at: .immediate)
        synthesizer.delegate = nil
        activeUtterance = nil
    }

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            // .playback keeps narration audible even with the silent switch on.
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try session.setActive(true)
        } catch {
            // Degrade silently — captions carry the story.
        }
    }

    private static func resolveVoice(for language: StorySpeech) -> AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices()
        if language == .patois,
           let jamican = voices.first(where: { $0.language.caseInsensitiveCompare("en-JM") == .orderedSame }) {
            return jamican
        }
        let preferred = language == .patois ? "en-US" : "en-US"
        if let exact = voices.first(where: { $0.language.caseInsensitiveCompare(preferred) == .orderedSame }) {
            return exact
        }
        return voices.first(where: { $0.language.lowercased().hasPrefix("en") })
            ?? AVSpeechSynthesisVoice(language: "en-US")
    }

    // MARK: - AVSpeechSynthesizerDelegate

    public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        if utterance === activeUtterance {
            activeUtterance = nil
        }
        // Never fire onFinished on cancel (Pitfall #3).
    }

    public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        guard utterance === activeUtterance else { return }
        activeUtterance = nil
        onFinished?()
    }
}
