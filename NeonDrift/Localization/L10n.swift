import Foundation
import SwiftUI

/// Runtime string lookup against an explicitly chosen `.lproj` bundle.
///
/// Using an explicit bundle (rather than `NSLocalizedString`, which follows the
/// device locale) is what lets the player switch language in-app and see it
/// apply immediately, with no relaunch.
@MainActor
final class L10n: ObservableObject {

    @Published private(set) var language: AppLanguage

    private var bundle: Bundle
    private static let englishBundle = L10n.bundle(for: .english)
    private static let sentinel = "\u{0}__l10n_missing__"

    init(language: AppLanguage = .defaultLanguage) {
        self.language = language
        self.bundle = L10n.bundle(for: language)
    }

    func setLanguage(_ newLanguage: AppLanguage) {
        guard newLanguage != language else { return }
        language = newLanguage
        bundle = L10n.bundle(for: newLanguage)
    }

    /// Resolve a key, falling back to English, then to the key itself.
    /// A raw key visible in the UI means a missing entry — `LocalizationAudit`
    /// catches those at launch in DEBUG builds.
    func t(_ key: String) -> String {
        let value = bundle.localizedString(forKey: key, value: Self.sentinel, table: nil)
        if value != Self.sentinel { return value }
        let english = Self.englishBundle.localizedString(forKey: key, value: Self.sentinel, table: nil)
        return english == Self.sentinel ? key : english
    }

    /// Sugar so views read `l10n("menu.newGame")`.
    func callAsFunction(_ key: String) -> String { t(key) }

    private static func bundle(for language: AppLanguage) -> Bundle {
        guard let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
              let localized = Bundle(path: path)
        else { return .main }
        return localized
    }
}
