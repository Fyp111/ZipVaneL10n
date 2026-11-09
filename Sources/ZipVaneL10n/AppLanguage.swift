import Foundation

/// 支持的语言。「跟随系统」之外，`rawValue` 就是表目录的语言代码。
public enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case system
    case zhHans = "zh-Hans"
    case zhHant = "zh-Hant"
    case english = "en"
    case korean = "ko"
    case japanese = "ja"
    case german = "de"
    case russian = "ru"
    case french = "fr"

    public var id: String { rawValue }

    /// 语言菜单里的名字：其它语言用母语写法（用户最认得），「跟随系统」
    /// 走翻译表随界面语言变化。
    public var displayName: String {
        switch self {
        case .system: return L10n.tr("跟随系统")
        case .zhHans: return "简体中文"
        case .zhHant: return "繁體中文"
        case .english: return "English"
        case .korean: return "한국어"
        case .japanese: return "日本語"
        case .german: return "Deutsch"
        case .russian: return "Русский"
        case .french: return "Français"
        }
    }

    public var isSystem: Bool { self == .system }

    /// 把 BCP-47 标识（`zh-Hans-CN`、`ko-KR`…）匹配到支持的语言；
    /// 繁体地区（TW/HK/MO/Hant）归 `zh-Hant`，其余中文归 `zh-Hans`。
    public static func matching(_ identifier: String) -> AppLanguage? {
        let lower = identifier.lowercased()
        if lower.hasPrefix("zh") {
            let isTraditional = lower.contains("hant")
                || lower.contains("tw") || lower.contains("hk")
                || lower.contains("mo")
            return isTraditional ? .zhHant : .zhHans
        }
        return allCases.first { $0 != .system && lower.hasPrefix($0.rawValue) }
    }

    /// 当前系统偏好里第一个被支持的语言；都不支持时回退简体中文。
    public static func systemPreference(preferred: [String] = Locale.preferredLanguages) -> AppLanguage {
        for identifier in preferred {
            if let match = matching(identifier) { return match }
        }
        return .zhHans
    }
}
