import XCTest
@testable import NeonDrift

final class SaveSystemTests: XCTestCase {

    private var fileName = ""

    private var fileURL: URL {
        let base = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("NeonDrift", isDirectory: true)
            .appendingPathComponent(fileName)
    }

    override func setUp() {
        super.setUp()
        fileName = "test-profile-\(UUID().uuidString).json"
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: fileURL)
        super.tearDown()
    }

    @MainActor
    func testNoProfileUntilOneIsStarted() {
        let manager = SaveManager(fileName: fileName)
        XCTAssertNil(manager.profile)
        XCTAssertFalse(manager.hasSavedGame)
    }

    @MainActor
    func testNewProfileIsWrittenToDiskAndReloads() {
        let manager = SaveManager(fileName: fileName)
        manager.startNewProfile()

        XCTAssertNotNil(manager.profile)
        XCTAssertTrue(FileManager.default.fileExists(atPath: fileURL.path))
        XCTAssertEqual(manager.profile?.schemaVersion, PlayerProfile.currentSchemaVersion)

        let reloaded = SaveManager(fileName: fileName)
        XCTAssertEqual(reloaded.profile?.characterPresetID, "ren")
    }

    @MainActor
    func testProgressPersistsAcrossReload() {
        let manager = SaveManager(fileName: fileName)
        manager.startNewProfile()
        manager.update { profile in
            profile.cityPulse = 120
            profile.completedMissions.insert("firstNightWalk")
            profile.discoveredLandmarks.insert("kiyomachiTower")
        }

        let reloaded = SaveManager(fileName: fileName)
        XCTAssertEqual(reloaded.profile?.cityPulse, 120)
        XCTAssertEqual(reloaded.profile?.completedMissions, ["firstNightWalk"])
        XCTAssertTrue(reloaded.hasSavedGame)
    }

    @MainActor
    func testFreshProfileDoesNotCountAsProgress() {
        // Continue should not appear just because the player tapped New Game.
        let manager = SaveManager(fileName: fileName)
        manager.startNewProfile()
        XCTAssertFalse(manager.hasSavedGame)
    }

    @MainActor
    func testCorruptSaveDoesNotBrickLaunch() throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("{ not json at all".utf8).write(to: fileURL)

        let manager = SaveManager(fileName: fileName)
        XCTAssertNil(manager.profile, "A corrupt save must start clean rather than crash")
        XCTAssertNotNil(manager.lastError, "The failure should be reported, not swallowed")
    }

    @MainActor
    func testUpdatedAtMovesOnSave() throws {
        let manager = SaveManager(fileName: fileName)
        manager.startNewProfile()
        let created = try XCTUnwrap(manager.profile?.createdAt)
        manager.update { $0.cityPulse += 5 }
        let updated = try XCTUnwrap(manager.profile?.updatedAt)
        XCTAssertGreaterThanOrEqual(updated, created)
    }
}
