// swift-tools-version: 6.0
import PackageDescription

/// 可移植的多语言运行时：`L10n` 管理器 + 内置 8 种语言的字符串表 + 语言
/// 选择组件。任何项目挂上这个包，就能得到「跟随系统 + 手动切换、即时生效」
/// 的本地化能力；字符串键直接使用源文案（本项目为简体中文），查不到翻译时
/// 原样回退，因此可以逐条渐进接入。
///
/// 内置语言：简体中文、繁體中文、English、한국어、日本語、Deutsch、
/// Русский、Français。新增语言 = 加一个 `<code>.lproj/Localizable.strings`。
let package = Package(
    name: "ZipVaneL10n",
    defaultLocalization: "zh-Hans",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "ZipVaneL10n", targets: ["ZipVaneL10n"])
    ],
    targets: [
        .target(
            name: "ZipVaneL10n",
            resources: [
                .process("Resources")
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "ZipVaneL10nTests",
            dependencies: ["ZipVaneL10n"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
