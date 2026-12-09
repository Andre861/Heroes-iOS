import XCTest
@testable import HeroesCore

final class UserDefaultsProgressStoreTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "com.jamaica.heroes.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        if let suiteName {
            defaults.removePersistentDomain(forName: suiteName)
        }
        super.tearDown()
    }

    func testFreshInstallDefaults() {
        let store = UserDefaultsProgressStore(defaults: defaults)
        XCTAssertTrue(store.loadCaptionsEnabled())
        XCTAssertTrue(store.loadNarrationEnabled())
        XCTAssertTrue(store.loadSoundEffectsEnabled())
        XCTAssertEqual(.english, store.loadLanguage())
        XCTAssertEqual(0, store.loadProgress().completedCount)
    }

    func testPersistenceAcrossInstancesSharingTheSameSuite() {
        let first = UserDefaultsProgressStore(defaults: defaults)
        first.markCompleted("nanny")
        first.setLanguage(.patois)
        first.setCaptionsEnabled(false)

        let second = UserDefaultsProgressStore(defaults: defaults)
        XCTAssertTrue(second.loadProgress().isCompleted("nanny"))
        XCTAssertTrue(second.loadProgress().isSeen("nanny"))
        XCTAssertEqual(.patois, second.loadLanguage())
        XCTAssertFalse(second.loadCaptionsEnabled())
    }

    func testResetProgressPreservesLanguageAndAudioSettings() {
        let store = UserDefaultsProgressStore(defaults: defaults)
        store.markCompleted("nanny")
        store.setLanguage(.patois)
        store.setNarrationEnabled(false)

        store.resetProgress()

        XCTAssertEqual(0, store.loadProgress().completedCount)
        XCTAssertFalse(store.loadProgress().isSeen("nanny"))
        XCTAssertEqual(.patois, store.loadLanguage())
        XCTAssertFalse(store.loadNarrationEnabled())
    }
}
