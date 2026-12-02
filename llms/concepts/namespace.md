# 命名空间系统

## 概述

DTBKit 的核心机制。通过在现有类型上添加 `.dtb` 命名空间，在不污染全局命名空间的前提下为任意类型添加扩展方法。

## 核心类型

所有核心类型都嵌套在 `DTB` 下。

### DTB

```swift
public enum DTB {}
```

静态命名空间根。`DTB.Wrapper`、`DTB.StaticWrapper`、`DTB.Kitable`、`DTB.Structable`，以及 `DTB.app`、`DTB.console`、`DTB.config`、`DTB.any`、`DTB.Providers` 都挂载在 `DTB` 下。

### DTB.Kitable — 引用类型协议

```swift
extension DTB {
    public protocol Kitable: AnyObject {}
}
```

`NSObject` 在 Core 中遵守该协议，因此所有 UIView / UIViewController 等引用类型自动获得实例和静态命名空间。

```swift
// 实例访问
UIView().dtb           // → DTB.Wrapper<UIView>
// 静态访问
UIView.dtb             // → DTB.StaticWrapper<UIView>
```

### DTB.Structable — 值类型协议

```swift
extension DTB {
    public protocol Structable {}
}
```

用法与 `DTB.Kitable` 一致，但用于值类型。当前遵守者按模块分布：

| 模块 | 类型 |
|---|---|
| Core | `Int` `Int8` `Int16` `Int32` `Int64` `Float` `Double` `String` `CGFloat` `Decimal` `Array` `Data` |
| Basic | `CGSize` `CGRect` `Date` `NSRange` `UIEdgeInsets` `Dictionary` |
| Theme | `UIFont.Weight` |

```swift
// 实例访问
"hello".dtb            // → DTB.Wrapper<String>
// 静态访问
Int.dtb                // → DTB.StaticWrapper<Int>
```

### DTB.Wrapper\<Base\> — 实例包装器

```swift
extension DTB {
    @dynamicMemberLookup
    public struct Wrapper<Base> {
        public let me: Base
        public var value: Base { me }
    }
}
```

- `me` — 被包装的原始对象
- `value` — 拆箱，返回原始对象
- `@dynamicMemberLookup` — 仅 `Base: AnyObject` 时可通过 keyPath 直接设置属性（见 [[chain]]）

### DTB.StaticWrapper\<T\> — 静态包装器

```swift
extension DTB {
    public struct StaticWrapper<T> {
        public init() {}
    }
}
```

仅作为静态方法的挂载点，本身不持有实例。`callAsFunction` 入口挂在这里，例如 `UIEdgeInsets.dtb(all: 8)`、`UIColor.dtb("dtb.bg")`。

## 自定义命名空间

在现有命名空间上补方法：

```swift
extension DTB.Wrapper where Base: UIView {
    public func testB() { }
}

UIView().dtb.testB()
```

如果要求「未引入 B 模块则调用直接编译失败」，`extension` 做不到——需要自定义 wrapper 类型与关键字。思路见 README 的「高级使用」与 wiki：

```swift
// In project B
extension UIView {
    public var b: MyNamespace<UIView> { .init(self) }
}
UIView().b.testB()

// In project A（未引入 B）：UIView().b.testB() 编译失败
```

## 关键理解

1. `.dtb` 返回 `DTB.Wrapper`，`DTB.Wrapper.value` 返回原始对象
2. 大部分方法返回 `Self`（即 `DTB.Wrapper`），支持链式调用
3. 引用类型用 `DTB.Kitable`，值类型用 `DTB.Structable`
4. `.dtb(...)` 是静态包装器上的 `callAsFunction`，用于构造或查找一个值
5. 命名空间只是入口，方法定义按功能分布在各 subspec（Basic / Theme / UIKit / Web / Map / Stream）

## 关联
- [[chain]] — 链式语法与构造入口
- [[provider]] — Provider 系统使用 ConstKey 注册
