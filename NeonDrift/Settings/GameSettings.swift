import Foundation
import SwiftUI

/// All player-facing preferences. Every change persists immediately, so a
/// force-quit or a crash never loses a setting the player just changed.
@MainActor
final class GameSettings: ObservableObject {

    // MARK: Language
    @Published var language: AppLanguage = .defaultLanguage        { didSet { persist() } }

    // MARK: Graphics
    @Published var graphicsPreset: GraphicsPreset = .fallbackDefault { didSet { persist() } }

    // MARK: Accessibility
    @Published var hapticsEnabled      = true  { didSet { persist() } }
    @Published var reducedMotion       = false { didSet { persist() } }
    @Published var screenShakeEnabled  = true  { didSet { persist() } }
    @Published var subtitlesEnabled    = true  { didSet { persist() } }
    @Published var textScale: Double   = 1.0   { didSet { persist() } }

    // MARK: Controls
    @Published var autoSprint                  = false { didSet { persist() } }
    @Published var invertCameraY               = false { didSet { persist() } }
    @Published var cameraSensitivity: Double   = 0.5   { didSet { persist() } }
    @Published var touchControlOpacity: Double = 0.75  { didSet { persist() } }

    // MARK: Audio
    @Published var masterVolume: Double   = 0.8 { didSet { persist() } }
    @Published var musicVolume: Double    = 0.7 { didSet { persist() } }
    @Published var effectsVolume: Double  = 0.9 { didSet { persist() } }
    @Published var ambienceVolume: Double = 0.8 { didSet { persist() } }

    // MARK: Flow state
    /// Drives "skip the opening after the first viewing" in Phase 1 / S20.
    @Published var hasSeenOpening = false { didSet { persist() } }

    var budget: RenderBudget { graphicsPreset.budget }

    // MARK: - Persistence

    private static let storageKey = "settings.v1"
    private let defaults: UserDefaults
    private var isLoading = false

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    private struct Snapshot: Codable {
        var language: AppLanguage
        var graphicsPreset: GraphicsPreset
        var hapticsEnabled: Bool
        var reducedMotion: Bool
        var screenShakeEnabled: Bool
        var subtitlesEnabled: Bool
        var textScale: Double
        var autoSprint: Bool
        var invertCameraY: Bool
        var cameraSensitivity: Double
        var touchControlOpacity: Double
        var masterVolume: Double
        var musicVolume: Double
        var effectsVolume: Double
        var ambienceVolume: Double
        var hasSeenOpening: Bool
    }

    private var snapshot: Snapshot {
        Snapshot(language: language, graphicsPreset: graphicsPreset,
                 hapticsEnabled: hapticsEnabled, reducedMotion: reducedMotion,
                 screenShakeEnabled: screenShakeEnabled, subtitlesEnabled: subtitlesEnabled,
                 textScale: textScale, autoSprint: autoSprint, invertCameraY: invertCameraY,
                 cameraSensitivity: cameraSensitivity, touchControlOpacity: touchControlOpacity,
                 masterVolume: masterVolume, musicVolume: musicVolume,
                 effectsVolume: effectsVolume, ambienceVolume: ambienceVolume,
                 hasSeenOpening: hasSeenOpening)
    }

    private func persist() {
        guard !isLoading else { return }
        guard let data = try? JSONEncoder().encode(snapshot) else {
            print("[Settings] Encode failed — settings not saved.")
            return
        }
        defaults.set(data, forKey: Self.storageKey)
    }

    private func load() {
        isLoading = true
        defer { isLoading = false }

        guard let data = defaults.data(forKey: Self.storageKey),
              let saved = try? JSONDecoder().decode(Snapshot.self, from: data)
        else { return }   // First launch: published defaults above already apply.

        language            = saved.language
        graphicsPreset      = saved.graphicsPreset
        hapticsEnabled      = saved.hapticsEnabled
        reducedMotion       = saved.reducedMotion
        screenShakeEnabled  = saved.screenShakeEnabled
        subtitlesEnabled    = saved.subtitlesEnabled
        textScale           = saved.textScale
        autoSprint          = saved.autoSprint
        invertCameraY       = saved.invertCameraY
        cameraSensitivity   = saved.cameraSensitivity
        touchControlOpacity = saved.touchControlOpacity
        masterVolume        = saved.masterVolume
        musicVolume         = saved.musicVolume
        effectsVolume       = saved.effectsVolume
        ambienceVolume      = saved.ambienceVolume
        hasSeenOpening      = saved.hasSeenOpening
    }

    func resetToDefaults() {
        isLoading = true
        language = .defaultLanguage
        graphicsPreset = .fallbackDefault
        hapticsEnabled = true
        reducedMotion = false
        screenShakeEnabled = true
        subtitlesEnabled = true
        textScale = 1.0
        autoSprint = false
        invertCameraY = false
        cameraSensitivity = 0.5
        touchControlOpacity = 0.75
        masterVolume = 0.8
        musicVolume = 0.7
        effectsVolume = 0.9
        ambienceVolume = 0.8
        isLoading = false
        persist()
    }
}
