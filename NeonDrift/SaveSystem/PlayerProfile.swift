import Foundation

/// Everything the player accumulates. Versioned from the start so later phases
/// can migrate saves instead of discarding them.
struct PlayerProfile: Codable, Equatable {

    static let currentSchemaVersion = 1

    var schemaVersion: Int = PlayerProfile.currentSchemaVersion

    // Progression
    var cityPulse: Int = 0
    var completedMissions: Set<String> = []
    var activeMissionID: String?
    var lastCheckpointID: String?

    // Discovery
    var discoveredLandmarks: Set<String> = []
    var collectedTags: Set<String> = []
    var unlockedCosmetics: Set<String> = []

    // Character (populated in S06/S07)
    var characterPresetID: String = "ren"
    var appearance: [String: String] = [:]

    // Bookkeeping
    var totalPlaySeconds: Double = 0
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    /// Drives whether the title screen offers Continue.
    var hasProgress: Bool {
        !completedMissions.isEmpty || activeMissionID != nil || cityPulse > 0
    }
}
