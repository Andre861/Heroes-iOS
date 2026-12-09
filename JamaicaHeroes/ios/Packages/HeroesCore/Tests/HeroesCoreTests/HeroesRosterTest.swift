import XCTest
@testable import HeroesCore

final class HeroesRosterTest: XCTestCase {
    func testRosterContainsExactlySevenHeroes() {
        XCTAssertEqual(7, HeroesRoster.count)
        XCTAssertEqual(7, HeroesRoster.all.count)
    }

    func testHeroIdsAreUnique() {
        let ids = HeroesRoster.all.map { $0.id }
        XCTAssertEqual(ids.count, Set(ids).count)
    }

    func testEveryHeroHasFourScenesNumberedOneToFour() {
        for hero in HeroesRoster.all {
            XCTAssertEqual(4, hero.scenes.count, "\(hero.id) scene count")
            XCTAssertEqual([1, 2, 3, 4], hero.scenes.map { $0.page }, "\(hero.id) page numbers")
        }
    }

    func testEverySceneHasEnglishAndPatoisCaptions() {
        for hero in HeroesRoster.all {
            for scene in hero.scenes {
                XCTAssertFalse(scene.captionEng.isEmpty, "\(hero.id) p\(scene.page) english")
                XCTAssertFalse(scene.captionPat.isEmpty, "\(hero.id) p\(scene.page) patois")
                XCTAssertFalse(scene.symbol.isEmpty, "\(hero.id) p\(scene.page) symbol")
            }
        }
    }

    func testNannyIsTheOnlyHeroine() {
        let heroines = HeroesRoster.all.filter { $0.heroine }
        XCTAssertEqual(1, heroines.count)
        XCTAssertEqual("nanny", heroines.first?.id)
    }

    func testRosterTitlesMatchTheSevenJISHeroProfiles() {
        XCTAssertEqual(
            [
                "nanny": "Nanny of the Maroons",
                "sharpe": "Samuel Sharpe",
                "garvey": "Marcus Mosiah Garvey",
                "gordon": "George William Gordon",
                "bogle": "Paul Bogle",
                "manley": "Norman Washington Manley",
                "bustamante": "Sir Alexander Bustamante"
            ],
            Dictionary(uniqueKeysWithValues: HeroesRoster.all.map { ($0.id, $0.title) })
        )
    }

    func testBothLanguagesKeepTheDocumentedNamesAndDatesOnTheRelevantPages() {
        let anchors: [String: (Int, String)] = [
            "nanny": (1, "Windward Maroons"),
            "sharpe": (2, "1831"),
            "garvey": (2, "1914"),
            "gordon": (2, "House of Assembly"),
            "bogle": (3, "1865"),
            "manley": (2, "1938"),
            "bustamante": (3, "1962")
        ]
        for (id, anchor) in anchors {
            let (page, term) = anchor
            let scene = HeroesRoster.requireHero(id).scenes.first { $0.page == page }!
            XCTAssertTrue(scene.captionEng.contains(term), "\(id) p\(page) English omits \(term)")
            XCTAssertTrue(scene.captionPat.contains(term), "\(id) p\(page) Patois omits \(term)")
        }
    }

    func testHeroByIdFindsKnownHeroesAndRejectsUnknownOnes() {
        XCTAssertNotNil(HeroesRoster.hero(byId: "bogle"))
        XCTAssertEqual("Paul Bogle", HeroesRoster.hero(byId: "bogle")?.name)
        XCTAssertNil(HeroesRoster.hero(byId: "napoleon"))
    }

    func testNarrationJoinsAllSceneCaptionsInOrder() {
        let hero = HeroesRoster.requireHero("nanny")
        let english = hero.narration(in: .english)
        for scene in hero.scenes {
            XCTAssertTrue(english.contains(scene.captionEng))
        }
    }

    func testPatoisNarrationDiffersFromEnglishNarration() {
        let hero = HeroesRoster.requireHero("sharpe")
        let english = hero.narration(in: .english)
        let patois = hero.narration(in: .patois)
        XCTAssertNotEqual(english, patois)
    }
}
