# Core 模块

## 概述

最小依赖层，只依赖 Foundation / CoreGraphics。提供命名空间、全局单例、Provider 注册与可选值校验。

## 核心类型

### DTB

```swift
public enum DTB {}
```

命名空间根。`DTB.app`、`DTB.console`、`DTB.config`（Basic）、`DTB.any` 都是它的静态成员。

### DTB.Wrapper / DTB.StaticWrapper

见 [[../concepts/namespace]]。

### ConstKey\<T\>

```swift
public struct ConstKey<ValueType> {
    public let key_: String
    public init(_ key: String = UUID().uuidString)
}
```

类型安全的键。用于 Provider 注册、`UserDefaults`、`AppManager`：

```swift
let key = DTB.ConstKey<[URL]>("dtb.all.bundles.url")
```

### AppManager

```swift
public final class AppManager {
    public static let shared = AppManager()
    public func get<Value>(_ key: DTB.ConstKey<Value>) -> Value?
    public func set<Value>(_ value: Value?, key: DTB.ConstKey<Value>)
    public func getWeak<Value: AnyObject>(_ key: DTB.ConstKey<Value>) -> Value?
    public func setWeak<Value: AnyObject>(_ value: Value?, key: DTB.ConstKey<Value>)
}
```

内存级键值存储。Basic 模块为它补充了 `isDebug()`、`displayName`、`version`、`build`。

### ConsoleManager

```swift
DTB.console.log(...)
DTB.console.error(...)
DTB.console.assert(...)
```

输出由 `ConsoleProvider` 接管；未注册时走默认实现。

```swift
public protocol ConsoleProvider: AnyObject {
    func log(_ item: Any, file: String, line: Int, function: String)
    func error(_ item: Any?, file: String, line: Int, function: String)
    func assert(_ item: Any?, file: String, line: Int, function: String)
}
```

注册：

```swift
DTB.Providers.register(MyConsoleProvider(), key: DTB.Providers.consoleKey)
```

### Weaker

```swift
public class Weaker<T: AnyObject> {
    public weak var value: T?
    public init(_ value: T? = nil)
}
```

让容器可以持有弱引用（数组 / 字典里放 `Weaker`）。

### AnyConvert（DTB.any）

```swift
DTB.any.int64(value)
DTB.any.int(value)
DTB.any.double(value)
DTB.any.cgFloat(value)
```

把 `Any?` 宽松转成具体数值；失败返回 `nil`。Theme / UIKit 模块为它追加了 `uiEdgeInsets` / `cgSize` / `cgVector` / `rectCorner` / 文本与图层枚举的解析。

### OptionalCheckable / NumberCheckable

```swift
public protocol OptionalCheckable {
    static func dtb_defaultValue() -> Self
    func dtb_isInvalid() -> Bool
}

public protocol NumberCheckable: OptionalCheckable {
    func dtb_isZero() -> Bool
    func dtb_isPositive() -> Bool
    func dtb_isNegative() -> Bool
}
```

内置遵守者：

| 协议 | 类型 |
|---|---|
| `OptionalCheckable` | `String` `Dictionary` `Array` `Set` `CGSize` `CGRect` `NSRange` |
| `NumberCheckable` | `Int` `Int8` `Int16` `Int32` `Int64` `Float` `Double` |

### Optional 扩展

```swift
let name: String? = nil
name.dtb_or("default")      // → String（无效时用默认值）
name.dtb_isInvalid()        // → Bool
name.dtb_isValid()          // → Bool

let count: Int? = nil
count.dtb_isInvalidOrZero() // → Bool
count.dtb_isPositive()      // → Bool
count.dtb_isNegative()      // → Bool
```

### Notifications

```swift
public enum DTB.Notifications {}
```

`NSNotification.Name` 的命名空间。UIKit 模块在其中定义了 `appNeedRestart`。

## 使用示例

```swift
DTB.console.log("start")

let cached = DTB.app.get(myKey) ?? []
DTB.app.set(cached, key: myKey)

let port = DTB.any.int(json["port"]) ?? 8080
```

## 关联

- [[../concepts/namespace]] · [[../concepts/provider]]
- [[basic]] — `DTB.config` 与 `AppManager` 扩展
