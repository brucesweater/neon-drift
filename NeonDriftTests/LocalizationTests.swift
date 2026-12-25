import XCTest
@testable import NeonDrift

/// The design rule is that all four languages move together. These tests make a
/// missed translation fail the build instead of shipping an English string
/// inside a Japanese menu.
final class LocalizationTests: XCTestCase {

    private func keys(for language: AppLanguage) throws -> Set<String> {
        try Set(strings(for: language).keys)
    }

    private func strings(for language: AppLanguage) throws -> [String: String] {
        let lproj = try XCTUnwrap(
            Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
            "Missing \(language.rawValue).lproj in the app bundle")
        let path = try XCTUnwrap(
            Bundle(path: lproj)?.path(forResource: "Localizable", ofType: "strings"),
            "Missing Localizable.strings in \(language.rawValue).lproj")
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
    }

    func testEveryLanguageCarriesEveryEnglishKey() throws {
        let english = try keys(for: .english)
        XCTAssertFalse(english.isEmpty, "English strings file is empty")

        for language in AppLanguage.allCases where language != .english {
            let other = try keys(for: language)
            let missing = english.subtracting(other).sorted()
            let extra = other.subtracting(english).sorted()
            XCTAssertTrue(missing.isEmpty,
                          "\(language.rawValue) is missing \(missing.count) key(s): \(missing.joined(separator: ", "))")
            XCTAssertTrue(extra.isEmpty,
                          "\(language.rawValue) has \(extra.count) key(s) not in English: \(extra.joined(separator: ", "))")
        }
    }

    func testNoTranslationIsBlank() throws {
        for language in AppLanguage.allCases {
            for (key, value) in try strings(for: language) {
                XCTAssertFalse(value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                               "\(language.rawValue) has a blank value for '\(key)'")
            }
        }
    }

    @MainActor
    func testMissingKeyFallsBackRatherThanCrashing() {
        let l10n = L10n(language: .japanese)
        XCTAssertEqual(l10n.t("not.a.real.key"), "not.a.real.key",
                       "An unknown key should surface as itself so it is visible in QA")
        XCTAssertEqual(l10n.t("menu.newGame"), "はじめから")
    }

    @MainActor
    func testLanguageNamesStayInNativeScriptWhateverTheCurrentLanguage() {
        // The selector must be readable to someone who cannot read the language
        // the app is currently in.
        for current in AppLanguage.allCases {
            let l10n = L10n(language: current)
            XCTAssertEqual(l10n.t(AppLanguage.japanese.nameKey), "日本語")
            XCTAssertEqual(l10n.t(AppLanguage.simplifiedChinese.nameKey), "简体中文")
            XCTAssertEqual(l10n.t(AppLanguage.spanish.nameKey), "Español")
            XCTAssertEqual(l10n.t(AppLanguage.english.nameKey), "English")
        }
    }

    @MainActor
    func testSwitchingLanguageChangesResolvedStrings() {
        let l10n = L10n(language: .english)
        XCTAssertEqual(l10n.t("menu.settings"), "Settings")
        l10n.setLanguage(.spanish)
        XCTAssertEqual(l10n.t("menu.settings"), "Ajustes")
        l10n.setLanguage(.simplifiedChinese)
        XCTAssertEqual(l10n.t("menu.settings"), "设置")
    }
}
