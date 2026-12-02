# Theme — 样式系统

## 概述

样式是「主题 JSON → 结构体 → 视图属性」的中间层。`DefaultStylesProvider` 解析 `*_style.json`，视图通过 `updateUI(_:)` 应用。

## StylesProvider 协议

```swift
public protocol StylesProvider {
    func createShapeStyle(_ param: Any?) -> DTB.ShapeStyle?
    func createGradientStyle(_ param: Any?) -> DTB.GradientStyle?
    func createTextStyle(_ param: Any?) -> DTB.TextStyle?
    func createContainerStyle(_ param: Any?) -> DTB.ContainerStyle?
    func createButtonStyle(_ param: Any?) -> DTB.ButtonStyle?
    func createLabelStyle(_ param: Any?) -> DTB.LabelStyle?
}
```

键：`DTB.Providers.stylesKey`。

## 样式类型

### ShapeStyle

```swift
public struct ShapeStyle {
    var corners: UIRectCorner?
    var radius: CornerRadiusStyle?
    var path: CGPath?
    var fillColor: UIColor?
    var strokeColor: UIColor?
    var strokeStart: CGFloat?
    var strokeEnd: CGFloat?
    var lineWidth: CGFloat?
    var miterLimit: CGFloat?
    var fillRule: CAShapeLayerFillRule?
    var lineCap: CAShapeLayerLineCap?
    var lineJoin: CAShapeLayerLineJoin?
    var lineDashPhase: CGFloat?
    var lineDashPattern: [NSNumber]?
}
```

### CornerRadiusStyle

```swift
public enum CornerRadiusStyle: Equatable {
    case none
    case fixed(CGFloat)
    case widthPercent(CGFloat)     // [0, 1] × bounds.width
    case heightPercent(CGFloat)    // [0, 1] × bounds.height
}

radius.radii(for: bounds)          // → CGSize
```

### GradientStyle

```swift
public struct GradientStyle {
    var shapeMask: DTB.ShapeStyle?
    var colors: [CGColor]?
    var locations: [NSNumber]?
    var startPoint: CGPoint?
    var endPoint: CGPoint?
    var type: CAGradientLayerType?
}
```

### TextStyle

```swift
public struct TextStyle {
    var font: UIFont?
    var textColor: UIColor?
}
```

### ContainerStyle

```swift
public struct ContainerStyle {
    var margin: UIEdgeInsets?
    var padding: UIEdgeInsets?
    var backgroundColor: UIColor?
    var shape: DTB.ShapeStyle?
    var gradient: DTB.GradientStyle?
}
```

### ButtonStyle

```swift
public struct ButtonStyle {
    var backgroundColor: UIColor?
    var contentEdgeInsets: UIEdgeInsets?
    var title: String?
    var textColor: UIColor?
    var font: UIFont?
    var attributedText: NSAttributedString?
    var image: UIImage?
    var tintColor: UIColor?
    var imageSize: CGSize?
    var imageDirection: DTB.FourDirection?
    var imageOffset: CGVector?
    var shape: DTB.ShapeStyle?
    var gradient: DTB.GradientStyle?
}
```

`ButtonStyle` 同时承载「数据」（title / image）与「样式」，应用入口是 `DTB.Button.setConfig(_:for:)`。

### LabelStyle

```swift
public struct LabelStyle {
    var backgroundColor: UIColor?
    var contentEdgeInsets: UIEdgeInsets?
    var textColor: UIColor?
    var font: UIFont?
    var numberOfLines: Int?
    var textAlignment: NSTextAlignment?
    var shape: DTB.ShapeStyle?
    var gradient: DTB.GradientStyle?
}
```

### DirectionStyle（EightDirection / FourDirection）

```swift
public enum FourDirection: String, CaseIterable { case top, left, bottom, right }
public enum EightDirection: String, CaseIterable {
    case right, bottomRight, bottom, bottomLeft, left, topLeft, top, topRight
}
```

`FourDirection` 与 `UIEdgeInsets` 的方位一致，用于图片方向。

## 使用方式

### 视图应用

```swift
shapeView.updateUI(shapeStyle)
gradientView.updateUI(gradientStyle)
containerView.updateUI(containerStyle)
label.updateUI(labelStyle)

button.setConfig(buttonStyle, for: .normal)
button.setShape(shapeStyle, for: .normal)
button.setGradient(gradientStyle, for: .normal)
```

### 字典解析（高级）

每种样式都有静态解析入口，参数与 Provider 的 `param` 同源：

```swift
DTB.ShapeStyle.style(jsonDict)
DTB.GradientStyle.style(jsonDict)
DTB.TextStyle.style(jsonDict)
DTB.ContainerStyle.style(jsonDict)
DTB.ButtonStyle.style(jsonDict)
DTB.LabelStyle.style(jsonDict)
```

### 从 Provider 取

```swift
let style = DTB.Providers.get(DTB.Providers.stylesKey)?.createLabelStyle("dtb.title")
```

## 样式 JSON

| 文件 | 对应模型 |
|---|---|
| `shape_style.json` | `ShapeStyle` |
| `gradient_style.json` | `GradientStyle` |
| `text_style.json` | `TextStyle` |
| `container_style.json` | `ContainerStyle` |
| `button_style.json` | `ButtonStyle` |
| `label_style.json` | `LabelStyle` |

### SportTheme 资源包

`Sources/Resources/SportTheme` 打包为 `DTBKitSportTheme.bundle`，包含上述 json、`colors.json`、`string_zh.json`、字体与 `Assets.xcassets`。使用时在 `setup(bundles:)` 里显式加入。

## 关联

- [[theme]] — Provider 与 ThemeManager
- [[uikit]] — `ShapeView` / `GradientView` / `ContainerView` / `Label` / `Button`
