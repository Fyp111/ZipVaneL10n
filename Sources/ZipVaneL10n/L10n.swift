import Foundation
import Observation

/// 运行时本地化管理器：按语言代码加载 `Localizable.strings` 表，键就是源
/// 文案（本项目为简体中文），查不到翻译时原样返回键——因此任何一层都可以
/// 低成本接入：把字面量换成 `L10n.tr("中文文案")` 即可，漏翻不会出乱码。
///
/// - `language` 是 `@Observable`：SwiftUI 在 `body` 里经 `tr(_:)` 读到它，
///   切换语言的瞬间所有在屏视图自动重渲染，无需重启。
/// - 类型不带 actor 隔离：模型层（引擎错误、文件类型名）在后台线程也能调。
@Observable
public final class L10n {

    /// 全局单例。**外部只读**：语言切换走实例方法 `setLanguage(_:)`，
    /// 不再让人随时把整张表换掉（曾经是 public var）。测试要隔离实例时用
    /// `replaceSharedForTesting(_:)`——internal，生产模块看不见。
    public private(set) static var shared = L10n()

    /// 测试专用：换掉全局实例，让每个用例从干净的 defaults 起步。
    /// internal 是有意的——宿主与业务模块调不到，编译期就挡掉。
    static func replaceSharedForTesting(_ instance: L10n) {
        shared = instance
    }

    /// UserDefaults 键；也暴露给宿主做迁移或同步。
    public static let defaultsKey = "zipvane.language"

    public private(set) var language: AppLanguage

    private let defaults: UserDefaults
    private let bundle: Bundle
    private let lock = NSRecursiveLock()
    private var tables: [String: [String: String]] = [:]

    #if DEBUG
    /// 截图/调试钩子：`-zipvaneLanguage en` 启动即锁定某种语言。
    private static let debugOverride: AppLanguage? = {
        let args = ProcessInfo.processInfo.arguments
        guard let index = args.firstIndex(of: "-zipvaneLanguage"),
              index + 1 < args.count,
              let language = AppLanguage(rawValue: args[index + 1]) else { return nil }
        return language
    }()
    #endif

    public init(defaults: UserDefaults = .standard, bundle: Bundle? = nil) {
        self.defaults = defaults
        self.bundle = bundle ?? Bundle.module
        #if DEBUG
        if let override = Self.debugOverride {
            self.language = override
            return
        }
        #endif
        let stored = defaults.string(forKey: Self.defaultsKey).flatMap(AppLanguage.init(rawValue:))
        self.language = stored ?? .system
    }

    /// 切换语言并持久化；在屏视图经 Observation 自动刷新。
    public func setLanguage(_ newLanguage: AppLanguage) {
        language = newLanguage
        defaults.set(newLanguage.rawValue, forKey: Self.defaultsKey)
    }

    /// 实际生效的语言。「跟随系统」解析为系统偏好里第一个被支持的语言。
    public var resolvedLanguage: AppLanguage {
        language.isSystem ? AppLanguage.systemPreference() : language
    }

    /// 查表。翻译缺失时原样返回键（键即简体中文源文案）。
    public func string(_ key: String) -> String {
        let code = resolvedLanguage.rawValue // 读到 `language`，UI 观察由此建立
        return table(for: code)[key] ?? key
    }

    // MARK: - 便捷入口

    /// 翻译一个源文案。视图、模型层都可以直接调用。
    public static func tr(_ key: String) -> String {
        shared.string(key)
    }

    /// 带参数的翻译：键里写 `%lld` / `%@` / `%.1f` 等占位符。
    public static func tr(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: shared.string(key), locale: .current, arguments: arguments)
    }

    // MARK: - 表加载

    /// 某语言表的全部键。宿主可用它做翻译覆盖率检查：各语言键集应一致。
    public func tableKeys(for language: AppLanguage) -> Set<String> {
        guard !language.isSystem else { return [] }
        return Set(table(for: language.rawValue).keys)
    }

    private func table(for code: String) -> [String: String] {
        lock.lock()
        defer { lock.unlock() }
        if let cached = tables[code] { return cached }
        let loaded = Self.loadTable(code: code, bundle: bundle)
        tables[code] = loaded
        return loaded
    }

    private nonisolated static func loadTable(code: String, bundle: Bundle) -> [String: String] {
        guard let path = bundle.path(
            forResource: "Localizable",
            ofType: "strings",
            inDirectory: nil,
            forLocalization: code
        ), let dictionary = NSDictionary(contentsOfFile: path) as? [String: String] else {
            return [:]
        }
        return dictionary
    }
}
