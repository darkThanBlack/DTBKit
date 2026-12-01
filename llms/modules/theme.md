# Theme — 颜色/字体/图片/国际化

> subspec: `DTBKit/Theme` | 源码: `Sources/Theme/` | 依赖: Core

## 概述

Theme 模块通过 Provider 模式提供可定制的主题系统。内置实现由 `ThemeManager` 统一持有和注册，业务可替换单个 Provider。

## 子模块

| 子模块 | Provider Key | 说明 |
|--------|-------------|------|
| Color | `Providers.colorKey` | 颜色系统 |
| Font | `Providers.fontKey` | 字体系统 |
| I18N | `Providers.stringKey` | 国际化字符串 |
| Image | `LocalImageProvider` `RemoteImageProvider` | 本地/远程图片 |

## Color — 颜色系统

### ColorProvider 协议

```swift
public protocol ColorProvider {
    func create(_ param: Any?) -> UIColor?
}
```

### DefaultColorProvider（默认实现）

由 `ThemeManager` 持有，`setup` 时自动注册，业务无需手动注册。读取 bundle 链中的 `colors.json`，按 `ColorMode` 选择 light / dark。

### UIColor 扩展

```swift
UIColor.dtb.create("dtb.bg")            // 颜色，失败回落 .red
UIColor.dtb.create(nullable: "dtb.bg")  // 颜色，失败返回 nil
```

## Font — 字体系统

### FontProvider 协议

```swift
public protocol FontProvider {
    func create(_ param: Any?) -> UIFont?
}
```

### FontStyle

```swift
public struct FontStyle {
    // 预定义样式枚举或结构
}
```

### DefaultFontProvider（默认实现）

由 `ThemeManager` 持有，`setup` 时自动注册。负责扫描 bundle 链中的 `.ttf` / `.otf` 并完成注册。

### UIFont 扩展

```swift
UIFont.dtb.create(size: 13.0, weight: .regular, name: "Lora")
UIFont.dtb.create(["size": 13.0, "weight": "medium"])
```

## I18N — 国际化

### StringProvider 协议

```swift
public protocol StringProvider {
    func create(_ param: Any?) -> String
    func create(format key: String, _ args: [String]) -> String
}
```

### DefaultI18NProvider（默认实现）

由 `ThemeManager` 持有，`setup` 时自动注册。解析 `string_<language>.json`，按 `LanguageMode` 选择当前语言。

### String 扩展

```swift
String.dtb.create("dtb.common.hint")              // → String
String.dtb.create(format: "dtb.deep.disk.load.time", "12:00")
```

## Image — 图片管理

### LocalImageProvider

本地图片加载协议。

### RemoteImageProvider

远程图片加载协议，Kingfisher/SDWebImage 模块实现了此协议。

### UIButton / UIImageView / UIImage 扩展

```swift
button.dtb.setImage(with: "https://...")
imageView.dtb.setImage(with: "https://...", placeholder: "placeholder")

UIImage.dtb.local("dtb.circle")   // 本地图，bundle 可空
UIImage.dtb.remote("https://...")
```

## ThemeManager

业务只需要接触 `ThemeManager`：

```swift
// bundle 链：按应用顺序排列，后面的覆盖前面的
// 必须显式包含 Bundle.main，否则主工程资源不参与
DTB.ThemeManager.shared.setup(bundles: [主题包, Bundle.main])

// 色彩模式：followSystem / light / dark
DTB.ThemeManager.shared.update(colorMode: .dark)

// 语言：followSystem / zh / en
DTB.ThemeManager.shared.update(language: .zh)

// 全量刷新
DTB.ThemeManager.shared.reloadData()
```

`setup` 会自动注册内置的 Color / Font / I18N / Style / LocalImage Provider。

### 替换单个 Provider

内置实现只负责默认值；业务可在 `setup` 之后注册自定义 Provider 覆盖对应 key：

```swift
DTB.Providers.register(MyColorProvider(), key: DTB.Providers.colorKey)
```

## 关联
- [[theme-styles]] — 样式系统（基于 Theme 构建）
- [[../concepts/provider]] — Provider 模式原理
- [[third-party]] — Kingfisher/SDWebImage 实现了远程图片协议
