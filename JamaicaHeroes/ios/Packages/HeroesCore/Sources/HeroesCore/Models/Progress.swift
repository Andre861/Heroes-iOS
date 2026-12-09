import Foundation

/// Snapshot of a child's progress through the hero stories.
///
/// - completedIds: heroes whose story was listened to all the way to the last page
/// - seenIds: heroes whose story was opened at least once
public struct StoryProgress: Equatable, Sendable {
    public let completedIds: Set<String>
    public let seenIds: Set<String>

    public init(completedIds: Set<String> = [], seenIds: Set<String> = []) {
        self.completedIds = completedIds
        self.seenIds = seenIds
    }

    public var completedCount: Int {
        completedIds.filter { HeroesRoster.hero(byId: $0) != nil }.count
    }

    public var totalCount: Int { HeroesRoster.count }

    public var percent: Int {
        totalCount == 0 ? 0 : (completedCount * 100) / totalCount
    }

    public var allComplete: Bool { completedCount == totalCount }

    public func isCompleted(_ heroId: String) -> Bool {
        completedIds.contains(heroId)
    }

    public func isSeen(_ heroId: String) -> Bool {
        seenIds.contains(heroId)
    }

    public func markingSeen(_ heroId: String) -> StoryProgress {
        StoryProgress(
            completedIds: completedIds,
            seenIds: seenIds.union([heroId])
        )
    }

    public func markingCompleted(_ heroId: String) -> StoryProgress {
        StoryProgress(
            completedIds: completedIds.union([heroId]),
            seenIds: seenIds.union([heroId])
        )
    }
}
