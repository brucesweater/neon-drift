import Foundation

/// The four shipping languages. `rawValue` matches the `.lproj` folder name.
enum AppLanguage: String, CaseIterable, Codable, Identifiable, Sendable {
    case english           = "en"
    case simplifiedChinese = "zh-Hans"
    case japanese          = "ja"
    case spanish           = "es"

    var id: String { rawValue }

    /// Key whose value is written in this language's own script in *every*
    /// `.strings` file, so the selector always reads natively.
    var nameKey: String {
        switch self {
        case .english:           return "settings.language.english"
        case .simplifiedChinese: return "settings.language.simplifiedChinese"
        case .japanese:          return "settings.language.japanese"
        case .spanish:           return "settings.language.spanish"
        }
    }

    /// English is the default on first launch by design — we deliberately do
    /// not auto-select from the device locale.
    static let defaultLanguage: AppLanguage = .english
}
