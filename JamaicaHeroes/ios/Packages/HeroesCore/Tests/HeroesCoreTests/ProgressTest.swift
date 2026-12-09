import XCTest
@testable import HeroesCore

final class ProgressTest: XCTestCase {
    func testFreshProgressReportsZeroPercentAndNoBadges() {
        let progress = StoryProgress()
        XCTAssertEqual(0, progress.completedCount)
        XCTAssertEqual(0, progress.percent)
        XCTAssertFalse(progress.allComplete)
        XCTAssertFalse(progress.isCompleted("nanny"))
        XCTAssertFalse(progress.isSeen("nanny"))
    }

    func testMarkSeenDoesNotAwardABadge() {
        let progress = StoryProgress().markingSeen("nanny")
        XCTAssertTrue(progress.isSeen("nanny"))
        XCTAssertFalse(progress.isCompleted("nanny"))
        XCTAssertEqual(0, progress.completedCount)
    }

    func testMarkCompletedAwardsABadgeAndMarksTheHeroSeen() {
        let progress = StoryProgress().markingCompleted("nanny")
        XCTAssertTrue(progress.isSeen("nanny"))
        XCTAssertTrue(progress.isCompleted("nanny"))
        XCTAssertEqual(1, progress.completedCount)
    }

    func testPercentRoundsDownAcrossTheRoster() {
        var progress = StoryProgress()
        progress = progress.markingCompleted("nanny")
        // 1 of 7 == 14 percent with integer division
        XCTAssertEqual(14, progress.percent)

        progress = progress.markingCompleted("sharpe")
        progress = progress.markingCompleted("garvey")
        // 3 of 7 == 42 percent
        XCTAssertEqual(42, progress.percent)
    }

    func testCompletingAllSevenUnlocksTheParade() {
        var progress = StoryProgress()
        for id in ["nanny", "sharpe", "garvey", "gordon", "bogle", "manley", "bustamante"] {
            progress = progress.markingCompleted(id)
        }

        XCTAssertEqual(7, progress.completedCount)
        XCTAssertEqual(100, progress.percent)
        XCTAssertTrue(progress.allComplete)
    }

    func testUnknownHeroIdsNeverInflateTheCompletedCount() {
        let progress = StoryProgress().markingCompleted("napoleon")
        XCTAssertEqual(0, progress.completedCount)
    }
}
