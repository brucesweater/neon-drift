#if DEBUG
import Foundation

/// Compares every shipping language's key set against English at launch.
///
/// The design rule is that all four languages are updated whenever a feature
/// introduces visible text. This makes a miss loud in the console instead of
/// silently shipping an English string inside a Japanese menu.
enum LocalizationAudit {

    @discardableResult
    static func run() -> Bool {
        guard let englishKeys = keys(for: .english) else {
            print("[L10nAudit] Could not read en.lproj — audit skipped.")
            return false
        }

        var clean = true
        for language in AppLanguage.allCases where language != .english {
            guard let otherKeys = keys(for: language) else {
                print("[L10nAudit] MISSING BUNDLE: \(language.rawValue).lproj")
                clean = false
                continue
            }
            let missing = englishKeys.subtracting(otherKeys).sorted()
            let extra   = otherKeys.subtracting(englishKeys).sorted()

            if !missing.isEmpty {
                print("[L10nAudit] \(language.rawValue) is missing \(missing.count) key(s): \(missing.joined(separator: ", "))")
                clean = false
            }
            if !extra.isEmpty {
                print("[L10nAudit] \(language.rawValue) has \(extra.count) key(s) not in English: \(extra.joined(separator: ", "))")
                clean = false
            }
        }

        print(clean
              ? "[L10nAudit] PASS — \(AppLanguage.allCases.count) languages, \(englishKeys.count) keys each."
              : "[L10nAudit] FAIL — close the gaps before ending the phase.")
        return clean
    }

    private static func keys(for language: AppLanguage) -> Set<String>? {
        guard let lprojPath = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
              let stringsPath = Bundle(path: lprojPath)?.path(forResource: "Localizable", ofType: "strings"),
              let dictionary = NSDictionary(contentsOfFile: stringsPath) as? [String: String]
        else { return nil }
        return Set(dictionary.keys)
    }
}
#endif
