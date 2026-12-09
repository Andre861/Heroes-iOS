import Foundation

/// Persists a child's progress, language choice and accessibility preferences
/// across app launches. Backed by UserDefaults on iOS (parity with Android
/// DataStore Preferences).
public protocol ProgressStore: Sendable {
    func loadProgress() -> StoryProgress
    func loadLanguage() -> StoryLanguage
    func loadCaptionsEnabled() -> Bool
    func loadNarrationEnabled() -> Bool
    func loadSoundEffectsEnabled() -> Bool

    func markSeen(_ heroId: String)
    func markCompleted(_ heroId: String)
    func setLanguage(_ language: StoryLanguage)
    func setCaptionsEnabled(_ enabled: Bool)
    func setNarrationEnabled(_ enabled: Bool)
    func setSoundEffectsEnabled(_ enabled: Bool)
    func resetProgress()
}

public final class UserDefaultsProgressStore: ProgressStore, @unchecked Sendable {
    private let defaults: UserDefaults

    private enum Keys {
        static let completed = "completed_hero_ids"
        static let seen = "seen_hero_ids"
        static let language = "story_language"
        static let captions = "captions_enabled"
        static let narration = "narration_enabled"
        static let soundEffects = "sound_effects_enabled"
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        // Critical: bool(forKey:) returns false when unset. Registering
        // defaults makes true the fresh-install default (Pitfall #4).
        defaults.register(defaults: [
            Keys.captions: true,
            Keys.narration: true,
            Keys.soundEffects: true,
            Keys.language: StoryLanguage.english.rawValue
        ])
    }

    public func loadProgress() -> StoryProgress {
        StoryProgress(
            completedIds: Set(defaults.stringArray(forKey: Keys.completed) ?? []),
            seenIds: Set(defaults.stringArray(forKey: Keys.seen) ?? [])
        )
    }

    public func loadLanguage() -> StoryLanguage {
        guard let raw = defaults.string(forKey: Keys.language),
              let language = StoryLanguage(rawValue: raw) else {
            return .english
        }
        return language
    }

    public func loadCaptionsEnabled() -> Bool { loadBool(key: Keys.captions) }
    public func loadNarrationEnabled() -> Bool { loadBool(key: Keys.narration) }
    public func loadSoundEffectsEnabled() -> Bool { loadBool(key: Keys.soundEffects) }

    private func loadBool(key: String) -> Bool {
        // Guard against the unset-key false pitfall even without register().
        if let value = defaults.object(forKey: key) as? Bool {
            return value
        }
        return true
    }

    public func markSeen(_ heroId: String) {
        var seen = loadProgress().seenIds
        seen.insert(heroId)
        defaults.set(Array(seen), forKey: Keys.seen)
    }

    public func markCompleted(_ heroId: String) {
        var progress = loadProgress()
        progress = progress.markingCompleted(heroId)
        defaults.set(Array(progress.completedIds), forKey: Keys.completed)
        defaults.set(Array(progress.seenIds), forKey: Keys.seen)
    }

    public func setLanguage(_ language: StoryLanguage) {
        defaults.set(language.rawValue, forKey: Keys.language)
    }

    public func setCaptionsEnabled(_ enabled: Bool) {
        defaults.set(enabled, forKey: Keys.captions)
    }

    public func setNarrationEnabled(_ enabled: Bool) {
        defaults.set(enabled, forKey: Keys.narration)
    }

    public func setSoundEffectsEnabled(_ enabled: Bool) {
        defaults.set(enabled, forKey: Keys.soundEffects)
    }

    public func resetProgress() {
        // Language + audio settings must survive reset (Android parity).
        defaults.removeObject(forKey: Keys.completed)
        defaults.removeObject(forKey: Keys.seen)
    }
}
