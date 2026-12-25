import XCTest
@testable import NeonDrift

final class SettingsPersistenceTests: XCTestCase {

    private var suiteName = ""
    private var defaults = UserDefaults.standard

    override func setUp() {
        super.setUp()
        suiteName = "neondrift.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName) ?? .standard
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    @MainActor
    func testFirstLaunchDefaults() {
        let settings = GameSettings(defaults: defaults)
        XCTAssertEqual(settings.language, .english,
                       "English must be the first-launch default, not the device locale")
        XCTAssertEqual(settings.graphicsPreset, .balanced,
                       "Balanced is the default preset — never Cinematic")
        XCTAssertTrue(settings.hapticsEnabled)
        XCTAssertFalse(settings.reducedMotion)
        XCTAssertFalse(settings.hasSeenOpening)
    }

    @MainActor
    func testChangesSurviveAReload() {
        let first = GameSettings(defaults: defaults)
        first.language = .japanese
        first.graphicsPreset = .batterySaver
        first.textScale = 1.25
        first.hapticsEnabled = false
        first.hasSeenOpening = true

        // A second instance reads from disk the way a relaunch would.
        let second = GameSettings(defaults: defaults)
        XCTAssertEqual(second.language, .japanese)
        XCTAssertEqual(second.graphicsPreset, .batterySaver)
        XCTAssertEqual(second.textScale, 1.25, accuracy: 0.001)
        XCTAssertFalse(second.hapticsEnabled)
        XCTAssertTrue(second.hasSeenOpening)
    }

    @MainActor
    func testResetRestoresDefaultsAndPersistsThem() {
        let settings = GameSettings(defaults: defaults)
        settings.language = .spanish
        settings.graphicsPreset = .cinematic
        settings.resetToDefaults()

        XCTAssertEqual(settings.language, .english)
        XCTAssertEqual(settings.graphicsPreset, .balanced)

        let reloaded = GameSettings(defaults: defaults)
        XCTAssertEqual(reloaded.language, .english, "Reset must be written, not just applied in memory")
        XCTAssertEqual(reloaded.graphicsPreset, .balanced)
    }

    func testPresetBudgetsAreOrderedSensibly() {
        let saver = GraphicsPreset.batterySaver.budget
        let balanced = GraphicsPreset.balanced.budget
        let cinematic = GraphicsPreset.cinematic.budget

        XCTAssertLessThan(saver.rainParticles, balanced.rainParticles)
        XCTAssertLessThan(balanced.rainParticles, cinematic.rainParticles)
        XCTAssertLessThan(saver.pedestrianPool, balanced.pedestrianPool)
        XCTAssertLessThan(balanced.drawDistance, cinematic.drawDistance)
        XCTAssertFalse(saver.shadowsEnabled, "Battery Saver must not pay for shadows")
        XCTAssertFalse(saver.bloomEnabled)
    }
}
