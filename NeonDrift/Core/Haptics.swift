import UIKit

/// Three-tier haptics, gated by the player's setting.
///
/// Deliberately event-driven only: nothing here fires continuously, so walking,
/// rain and passing traffic never buzz the phone.
@MainActor
enum Haptics {

    enum Strength {
        /// UI taps, collectible pickup, successful interaction.
        case light
        /// Mission start, checkpoint, major discovery.
        case medium
        /// Mission complete, major cinematic beat.
        case strong
    }

    private static var isEnabled = true

    static func configure(enabled: Bool) { isEnabled = enabled }

    static func play(_ strength: Strength) {
        guard isEnabled else { return }
        let style: UIImpactFeedbackGenerator.FeedbackStyle
        switch strength {
        case .light:  style = .light
        case .medium: style = .medium
        case .strong: style = .heavy
        }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }
}
