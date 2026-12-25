import Foundation

/// Owns the on-disk player profile.
///
/// Writes are atomic, so a background interruption or a crash mid-write leaves
/// the previous good save intact rather than a truncated file.
@MainActor
final class SaveManager: ObservableObject {

    @Published private(set) var profile: PlayerProfile?
    @Published private(set) var lastError: String?

    private let fileURL: URL

    init(fileName: String = "player-profile.json") {
        let base = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        let directory = base.appendingPathComponent("NeonDrift", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        self.fileURL = directory.appendingPathComponent(fileName)
        load()
    }

    var hasSavedGame: Bool { profile?.hasProgress ?? false }

    // MARK: - Lifecycle

    func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            profile = nil
            return
        }
        do {
            let data = try Data(contentsOf: fileURL)
            var decoded = try JSONDecoder().decode(PlayerProfile.self, from: data)
            decoded = migrate(decoded)
            profile = decoded
            lastError = nil
        } catch {
            // A corrupt save must not brick the app. Report and start clean.
            lastError = "Save could not be read: \(error.localizedDescription)"
            print("[Save] \(lastError!)")
            profile = nil
        }
    }

    @discardableResult
    func save() -> Bool {
        guard var current = profile else { return false }
        current.updatedAt = Date()
        profile = current
        do {
            let data = try JSONEncoder().encode(current)
            try data.write(to: fileURL, options: [.atomic])
            lastError = nil
            return true
        } catch {
            lastError = "Save failed: \(error.localizedDescription)"
            print("[Save] \(lastError!)")
            return false
        }
    }

    func startNewProfile() {
        profile = PlayerProfile()
        save()
    }

    func update(_ mutate: (inout PlayerProfile) -> Void) {
        var working = profile ?? PlayerProfile()
        mutate(&working)
        profile = working
        save()
    }

    func deleteProfile() {
        try? FileManager.default.removeItem(at: fileURL)
        profile = nil
    }

    // MARK: - Migration

    private func migrate(_ incoming: PlayerProfile) -> PlayerProfile {
        var working = incoming
        if working.schemaVersion < PlayerProfile.currentSchemaVersion {
            // No migrations yet — v1 is the first schema. Future versions step
            // through here one version at a time.
            working.schemaVersion = PlayerProfile.currentSchemaVersion
        }
        return working
    }
}
