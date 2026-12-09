import Foundation
import Observation

/// Typed navigation routes — 1:1 port of the HeroesNavHost route graph.
public enum AppRoute: Hashable {
    case story(heroId: String)
    case rewards
    case settings
}

/// Owns the NavigationStack path for the root destination.
@MainActor
@Observable
public final class AppRouter {
    public var path: [AppRoute] = []

    public init() {}

    public func openHero(_ heroId: String) {
        path.append(.story(heroId: heroId))
    }

    public func openRewards() {
        path.append(.rewards)
    }

    public func openSettings() {
        path.append(.settings)
    }

    /// Equivalent to popUpTo(HERO_LIST) + navigate(REWARDS).
    public func openRewardsReplacingStory() {
        path = [.rewards]
    }

    /// Equivalent to popUpTo(HERO_LIST) + navigate(STORY).
    public func openHeroFromRewards(_ heroId: String) {
        path = [.story(heroId: heroId)]
    }

    public func pop() {
        if !path.isEmpty { path.removeLast() }
    }
}
