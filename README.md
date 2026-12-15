# ZipVaneL10n

可移植的多语言运行时：内置 8 种语言字符串表、语言选择组件和即时切换能力。

字符串键直接使用源文案；查不到翻译时回退到原键，适合逐步接入本地化。

## 平台

- iOS 17+
- macOS 14+

## 安装

```swift
dependencies: [
    .package(url: "https://github.com/fuyunpeng/ZipVaneL10n.git", from: "0.1.0")
]
```

## 产品

| Product | 说明 |
| --- | --- |
| `ZipVaneL10n` | 多语言运行时与语言选择组件 |

## 内置语言

简体中文、繁體中文、English、한국어、日本語、Deutsch、Русский、Français。

## 测试

```bash
swift test
```
