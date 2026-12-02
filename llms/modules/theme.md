# Theme — 颜色 / 字体 / 图片 / 国际化

## 概述

`DTBKit/Theme` 依赖 `Core`。主题数据来自 bundle 链里的 JSON / 字体 / 图片资源，由 `ThemeManager` 统一加载，通过 Provider 暴露给业务；读取入口收束在 `Type.dtb(...)`。

## 子模块

| 资源 | JSON / 文件 | Provider |
|---|---|---|
| 颜色 | `colors.json` | `ColorProvider` |
| 国际化 | `string_zh.json` / `string_en.json` | `StringProvider` |
| 字体 | `*.ttf` / `*.otf` | `FontProvider` |
| 图片 | bundle / xcassets | `LocalImageProvider` |
| 样式 | `shape_style.json` / `gradient_style.json` / `text_style.json` / `container_style.json` / `button_style.json` / `label_style.json` | `StylesProvider` |

## Color — 颜色系统

### ColorProvider 协议

```swift
public protocol ColorProvider {
    func create(_ param: Any?) -> UIColor?
}
```

### DefaultColorProvider

由 `ThemeManager` 持有，`setup` 时自动注册。读取 bundle 链中的 `colors.json`，按 `ColorMode`（light / dark）选择，缺失深色值时用 `luminanceInvertedColor()` 自动推算。key 缺失时会尝试按 HEX 解析。

### UIColor 扩展

```swift
UIColor.dtb("dtb.bg")              // 失败回落 .red
UIColor.dtb(nullable: "dtb.bg")    // 失败返回 nil

UIColor.dtb.hex("#FF0000")
UIColor.dtb.hex(0xFF0000)
UIColor.dtb.hex("#FF0000", alpha: 0.5)
UIColor.dtb.hex(argb: "#80FF0000")
UIColor.dtb.hex(rgba: "#FF000080")
UIColor.dtb.anyHex("rgb.a 形式 / Int64 / String")
```

颜色实例判断：

```swift
color.dtb.isLight()                   // WCAG 2，阈值 0.5
color.dtb.isDark()
color.dtb.luminance()                 // CIE 1931 相对亮度
color.dtb.luminanceInvertedColor()    // 保持色相的亮度反转
```

## Font — 字体系统

### FontProvider 协议

```swift
public protocol FontProvider {
    func create(_ param: Any?) -> UIFont?
}
```

### DefaultFontProvider

扫描 bundle 链中的 `.ttf` / `.otf` 并注册；同名只注册一次。支持从字典参数构造：

```swift
["size": 13.0, "weight": "medium", "name": "Lora"]
```

### UIFont 扩展

```swift
UIFont.dtb(size: 13.0, weight: .regular, name: "Lora")
UIFont.dtb(["size": 13.0, "weight": "medium"])
```

### UIFont.Weight 扩展

```swift
UIFont.Weight.dtb("semibold")     // → UIFont.Weight?
UIFont.Weight.dtb(0.5)            // → UIFont.Weight?
UIFont.Weight.medium.dtb.variant() // → "Medium"
```

`variant()` 规则为 `fontname-variant.extension`，未知值回落到原始数值字符串。

## I18N — 国际化

### StringProvider 协议

```swift
public protocol StringProvider {
    func create(_ param: Any?) -> String
    func create(format key: String, _ args: [String]) -> String
}
```

### DefaultI18NProvider

读取 `string_<language>.json`，按 `LanguageMode` 选择当前语言；缺失时返回空串。

### String 扩展

```swift
String.dtb("dtb.common.hint")                                  // → String
String.dtb(format: "dtb.deep.disk.load.time", "12:00")         // → String
```

## Image — 图片管理

### LocalImageProvider

```swift
public protocol LocalImageProvider {
    func create(_ param: Any?, bundle: Any?) -> UIImage?
}
```

按 bundle 链顺序查找，先命中先用；`param` 支持图片名或文件 URL，`bundle` 可指定优先搜索的 bundle。

### UIImage 扩展

```swift
UIImage.dtb.local("icon")                  // → UIImage?
UIImage.dtb.local(path, bundle: bundle)    // → UIImage?
```

远程加载见 [[basic]] 的 `UIImage.dtb.remote` 与 [[third-party]]。

## ThemeManager

```swift
DTB.ThemeManager.shared.setup(bundles: [Bundle.dtb("DTBKitSportTheme"), Bundle.main].compactMap { $0 })

DTB.ThemeManager.shared.context             // DTB.ThemeContext
DTB.ThemeManager.shared.bundles             // [Bundle]
DTB.ThemeManager.shared.debugSnapshot       // DTB.ThemeSnapshot

DTB.ThemeManager.shared.updateContext(ctx)
DTB.ThemeManager.shared.update(colorMode: .dark)
DTB.ThemeManager.shared.update(language: .en)
DTB.ThemeManager.shared.reloadData()
```

规则：

- `bundles` 越靠后优先级越高（后覆盖）；必须显式包含 `Bundle.main`
- `reloadData()` 顺序固定：颜色 → 字符串 → 字体 → 样式（样式解析依赖前两者）
- `updateContext` / `update(colorMode:)` 会把上下文写入 `UserDefaults`

### ThemeContext

```swift
public struct ThemeContext: Codable {
    public var colorMode: ColorMode       // .followSystem / .light / .dark
    public var language: LanguageMode     // .followSystem / .zh / .en
}
```

### ThemeSnapshot

```swift
DTB.ThemeSnapshot(
    colors: [String: [String: UIColor]],
    strings: [String: [String: String]],
    fonts: Set<String>,
    styles: [String: [String: Any]]
)
```

`debugSnapshot` 供调试 / 画廊读取解析结果，不要把它当作业务数据源。

## 关联

- [[theme-styles]] — 样式模型与解析
- [[../concepts/provider]] — Provider 注册
