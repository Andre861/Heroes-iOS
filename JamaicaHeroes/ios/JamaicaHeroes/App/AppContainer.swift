import Foundation
import HeroesCore
import Observation

/// Lightweight dependency container replacing Hilt CoreModule.
/// Injected at the root via `.environment(container)` and its members.
@MainActor
@Observable
public final class AppContainer {
    public let repository: HeroRepository
    public let router = AppRouter()

    /// Factory so unit tests can substitute a fake narrator.
    public let narratorFactory: @MainActor () -> AVSpeechSynthesizerNarrator

    public init(
        repository: HeroRepository,
        narratorFactory: @escaping @MainActor () -> AVSpeechSynthesizerNarrator = { AVSpeechSynthesizerNarrator() }
    ) {
        self.repository = repository
        self.narratorFactory = narratorFactory
    }

    public convenience init(store: any ProgressStore) {
        self.init(repository: HeroRepository(store: store))
    }

    public convenience init() {
        self.init(store: UserDefaultsProgressStore(defaults: .standard))
    }

    public func makeNarrator() -> AVSpeechSynthesizerNarrator {
        narratorFactory()
    }
}
