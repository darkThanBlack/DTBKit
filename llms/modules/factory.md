# Factory — 系统类型构造入口

> 源码: `Sources/Basic/Factory/` | 依赖: Core

为 Foundation / CoreGraphics 的值类型提供 `.dtb` 接入与构造入口。

## DTB.Structable conformance

Core：

```swift
extension Int: DTB.Structable {}
// Int8 / Int16 / Int32 / Int64 / Float / Double / String / CGFloat / Decimal / Array / Data
```

Basic：

```swift
extension CGSize: DTB.Structable {}
extension CGRect: DTB.Structable {}
extension Date: DTB.Structable {}
extension NSRange: DTB.Structable {}
extension UIEdgeInsets: DTB.Structable {}
extension Dictionary: DTB.Structable {}
```

Theme：

```swift
extension UIFont.Weight: DTB.Structable {}
```

没有对应 conformance 的类型无法使用 `.dtb`。

## 构造入口（callAsFunction）

```swift
UIEdgeInsets.dtb(1, 2, 3, 4)
UIEdgeInsets.dtb(horizontal: 12, vertical: 8)
UIEdgeInsets.dtb(all: 8)

CGSize.dtb(320, 480)
CGSize.dtb(square: 8)

CGRect.dtb(0, 0, 100, 50)
CGRect.dtb(origin: .zero, size: size)

NSRange.dtb(0, 10)

Date.dtb(s: 1764000000)
Date.dtb(s: 1764000000.5)
Date.dtb(s: "1764000000")
Date.dtb(ms: 1764000000000)
Date.dtb(ms: "1764000000000")

NSError.dtb("网络错误")
NSError.dtb("网络错误", code: 404)
NSError.dtb.ignore()

NSDecimalNumber.dtb("123.45")
```

重载约束见 `CLAUDE.md` 的「便捷初始化与重载规范」：位置参数重载必须全参数、同参数个数不并存可隐式互转的类型、语义不同用标签区分。

