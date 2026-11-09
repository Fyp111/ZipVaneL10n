import XCTest
@testable import ZipVaneL10n

final class L10nTests: XCTestCase {

    override func setUp() {
        super.setUp()
        // 每个用例从干净状态开始：不读落盘偏好。
        L10n.replaceSharedForTesting(
            L10n(defaults: UserDefaults(suiteName: "L10nTests-\(UUID().uuidString)")!)
        )
    }

    // MARK: - 表一致性

    /// 各语言表必须覆盖同一组键，缺一条就会出现「某语言漏翻」的隐性回退。
    func testAllLanguageTablesShareTheSameKeySet() {
        let languages: [AppLanguage] = [.zhHant, .english, .korean, .japanese, .german, .russian, .french]
        let reference = L10n.shared.tableKeys(for: .english)
        XCTAssertFalse(reference.isEmpty, "en 表是空的——资源可能没有被打进包里")
        for language in languages {
            let keys = L10n.shared.tableKeys(for: language)
            let missing = reference.subtracting(keys)
            let extra = keys.subtracting(reference)
            XCTAssertTrue(missing.isEmpty, "\(language.rawValue) 缺键：\(missing.sorted().prefix(5))")
            XCTAssertTrue(extra.isEmpty, "\(language.rawValue) 多键：\(extra.sorted().prefix(5))")
        }
    }

    // MARK: - 运行时切换

    func testSwitchingLanguageTranslatesImmediately() {
        L10n.shared.setLanguage(.english)
        XCTAssertEqual(L10n.tr("文件"), "Files")
        XCTAssertEqual(L10n.tr("我的文件"), "My Files")

        L10n.shared.setLanguage(.zhHant)
        XCTAssertEqual(L10n.tr("文件"), "檔案")

        L10n.shared.setLanguage(.japanese)
        XCTAssertEqual(L10n.tr("文件"), "ファイル")
    }

    func testMissingKeyFallsBackToSource() {
        L10n.shared.setLanguage(.english)
        XCTAssertEqual(L10n.tr("不存在的键"), "不存在的键")
    }

    func testFormatArguments() {
        L10n.shared.setLanguage(.english)
        XCTAssertEqual(L10n.tr("已解压 %lld 个条目", 12), "Extracted 12 entries")
        XCTAssertEqual(L10n.tr("解压到「%@」", "备份"), "Extract to “备份”")
        XCTAssertEqual(L10n.tr("%lld × %lld 像素", 1920, 1080).replacingOccurrences(of: ",", with: ""), "1920 × 1080 px")
    }

    // MARK: - 跟随系统

    func testSystemPreferenceMatching() {
        XCTAssertEqual(AppLanguage.matching("zh-Hans-CN"), .zhHans)
        XCTAssertEqual(AppLanguage.matching("zh-Hant-TW"), .zhHant)
        XCTAssertEqual(AppLanguage.matching("zh_TW"), .zhHant)
        XCTAssertEqual(AppLanguage.matching("zh-HK"), .zhHant)
        XCTAssertEqual(AppLanguage.matching("ko-KR"), .korean)
        XCTAssertEqual(AppLanguage.matching("ja-JP"), .japanese)
        XCTAssertEqual(AppLanguage.matching("de-DE"), .german)
        XCTAssertEqual(AppLanguage.matching("ru"), .russian)
        XCTAssertEqual(AppLanguage.matching("fr-CA"), .french)
        XCTAssertEqual(AppLanguage.matching("en-US"), .english)
        XCTAssertNil(AppLanguage.matching("pt-BR"))
        XCTAssertEqual(AppLanguage.systemPreference(preferred: ["ja", "en"]), .japanese)
        XCTAssertEqual(AppLanguage.systemPreference(preferred: ["pt-BR", "es"]), .zhHans)
    }

    func testSystemModeResolvesAtQueryTime() {
        L10n.shared.setLanguage(.system)
        XCTAssertEqual(L10n.shared.resolvedLanguage, AppLanguage.systemPreference())
    }

    // MARK: - 持久化

    func testLanguagePersistsToDefaults() throws {
        let suite = UserDefaults(suiteName: "L10nTests-persist-\(UUID().uuidString)")!
        let l10n = L10n(defaults: suite)
        l10n.setLanguage(.german)
        XCTAssertEqual(suite.string(forKey: L10n.defaultsKey), "de")

        // 新实例读回同一偏好。
        let reloaded = L10n(defaults: suite)
        XCTAssertEqual(reloaded.language, .german)
    }

    func testLanguageDisplayNameIsNative() {
        XCTAssertEqual(AppLanguage.german.displayName, "Deutsch")
        XCTAssertEqual(AppLanguage.korean.displayName, "한국어")
        // 「跟随系统」走翻译表，随界面语言切换。
        L10n.shared.setLanguage(.english)
        XCTAssertEqual(AppLanguage.system.displayName, "Follow System")
    }
}
