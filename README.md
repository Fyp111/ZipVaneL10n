# ZipVaneL10n

[![CI](https://github.com/Fyp111/ZipVaneL10n/actions/workflows/ci.yml/badge.svg)](https://github.com/Fyp111/ZipVaneL10n/actions/workflows/ci.yml)

可移植的多语言运行时：内置 8 种语言字符串表、语言选择组件和即时切换能力。

字符串键直接使用源文案；查不到翻译时回退到原键，适合逐步接入本地化。

## 定位（先看这里）

- **一句话**：ZipVane 全系的**多语言底座**——把中文源文案包成 `L10n.tr("…")`，切换语言时全 App 文案即时刷新。
- **它解决什么**：让 9 个包共用一套语言状态；漏翻译不会崩、不会显示 key，而是回退中文原文，因此可以先上线再逐步补翻译。
- **在体系中的位置**：最底层、**零依赖**；被 `ZipVaneCore` / `ZipVaneFiles` / `ZipVanePreview` / `ZipVaneKit` / `ImageEditKit` 全部依赖。
- **什么时候用**：任何要显示给用户看的文字（视图文案、错误信息、文件类型名）；需要语言切换或跟随系统时。
- **什么时候不用**：纯内部日志、调试字符串、不需要国际化的工具代码。
- **体系全图**：见 [ZipVaneKit 的整套体系地图](https://github.com/Fyp111/ZipVaneKit#整套体系地图)。

## 平台

- iOS 17+
- macOS 14+

## 安装

```swift
dependencies: [
    .package(url: "https://github.com/Fyp111/ZipVaneL10n.git", from: "0.1.0")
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
