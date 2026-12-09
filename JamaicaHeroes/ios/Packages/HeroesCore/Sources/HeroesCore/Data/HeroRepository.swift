import Foundation
import Observation

/// Single source of truth for hero content and a child's progress.
/// Replaces Android's HeroRepository (StateFlow-backed) with @Observable
/// properties initialised synchronously from the store (zero flicker).
@MainActor
@Observable
public final class HeroRepository {
    public let heroes: [Hero] = HeroesRoster.all

    public var progress: StoryProgress
    public var language: StoryLanguage
    public var captionsEnabled: Bool
    public var narrationEnabled: Bool
    public var soundEffectsEnabled: Bool

    private let store: any ProgressStore

    public init(store: any ProgressStore) {
        self.store = store
        self.progress = store.loadProgress()
        self.language = store.loadLanguage()
        self.captionsEnabled = store.loadCaptionsEnabled()
        self.narrationEnabled = store.loadNarrationEnabled()
        self.soundEffectsEnabled = store.loadSoundEffectsEnabled()
    }

    public func hero(byId id: String) -> Hero? {
        HeroesRoster.hero(byId: id)
    }

    public func markSeen(_ heroId: String) {
        store.markSeen(heroId)
        progress = store.loadProgress()
    }

    public func markCompleted(_ heroId: String) {
        store.markCompleted(heroId)
        progress = store.loadProgress()
    }

    public func setLanguage(_ language: StoryLanguage) {
        store.setLanguage(language)
        self.language = language
    }

    public func setCaptionsEnabled(_ enabled: Bool) {
        store.setCaptionsEnabled(enabled)
        captionsEnabled = enabled
    }

    public func setNarrationEnabled(_ enabled: Bool) {
        store.setNarrationEnabled(enabled)
        narrationEnabled = enabled
    }

    public func setSoundEffectsEnabled(_ enabled: Bool) {
        store.setSoundEffectsEnabled(enabled)
        soundEffectsEnabled = enabled
    }

    public func resetProgress() {
        store.resetProgress()
        progress = StoryProgress()
    }
}
