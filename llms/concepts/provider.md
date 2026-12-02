# Provider 依赖注入

## 概述

DTBKit 中一些功能（HUD、Toast、Alert、主题、国际化、图片加载等）采用 Provider 模式。框架只定义**接口规范**，实际实现由调用方注册。这允许完全替换默认行为而不修改框架代码。

## 核心类型

### DTB.Providers

```swift
extension DTB {
    public enum Providers {
        public static func register<T>(_ value: T?, key: DTB.ConstKey<T>)
        public static func unregister<T>(_ key: DTB.ConstKey<T>)
        public static func get<T>(_ key: DTB.ConstKey<T>) -> T?
    }
}
```

### ConstKey\<T\>

```swift
public struct ConstKey<ValueType> {
    public let key_: String
    public init(_ key: String = UUID().uuidString)
}
```

类型安全的注册键。每个 Provider 有对应的 `ConstKey`，不传 key 时用 UUID 生成一个局部临时键。

### AppManager

Provider 的底层存储依赖 `DTB.app`（`AppManager`），本质是一个内存字典：

```swift
DTB.app.set(value, key: key)        // 写入
DTB.app.get(key)                    // 读取，返回 T?
DTB.app.set(nil, key: key)          // 移除
DTB.app.setWeak(value, key: key)    // 弱引用写入
DTB.app.getWeak(key)                // 弱引用读取
```

## 注册模式

### 标准流程

```swift
private func providers() {
    // 主题最优先，其他控件可能依赖它
    DTB.ThemeManager.shared.setup(bundles: [Bundle.dtb("DTBKitSportTheme"), Bundle.main].compactMap { $0 })

    if #available(iOS 13.0, *) {
        DTB.Providers.register(DTB.DefaultSceneProvider(), key: DTB.Providers.sceneKey)
    }
    DTB.Providers.register(DTB.DefaultWindowProvider(window), key: DTB.Providers.windowKey)

    DTB.Providers.register(DTB.DefaultHUDProvider(), key: DTB.Providers.hudKey)
    DTB.Providers.register(DTB.DefaultToastProvider(), key: DTB.Providers.toastKey)
    DTB.Providers.register(DTB.DefaultAlertProvider(), key: DTB.Providers.alertKey)
}
```

### 已经注册后替换

```swift
DTB.Providers.register(MyCustomHUDProvider(), key: DTB.Providers.hudKey)
// 或先移除
DTB.Providers.unregister(DTB.Providers.hudKey)
```

### 运行时获取

```swift
if let hud = DTB.Providers.get(DTB.Providers.hudKey) {
    hud.showHUD(on: view, param: "加载中...")
}
```

大多数功能还提供了收束入口，业务侧通常不直接拿 Provider：

```swift
view.dtb.showHUD("加载中...")
view.dtb.hideHUD()
view.dtb.toast("完成")
UIViewController.dtb.showAlert(on: nil, param: DTB.Alert(title: "提示"))
```

## 已有 Provider Key 清单

| Key | 协议 | 所在模块 | 说明 |
|-----|------|----------|------|
| `consoleKey` | `ConsoleProvider` | Core | 日志出口 |
| `windowKey` | `WindowProvider` | Basic | keyWindow |
| `sceneKey` | `SceneProvider` | Basic | keyWindowScene（iOS 13+） |
| `remoteImageKey` | `RemoteImageProvider` | Basic | 远程图片加载 |
| `imageViewSetImageKey` | `ImageViewSetImageProvider` | Basic | ImageView 远程设图 |
| `buttonSetImageKey` | `ButtonSetImageProvider` | Basic | Button 远程设图 |
| `colorKey` | `ColorProvider` | Theme | 颜色主题 |
| `stringKey` | `StringProvider` | Theme | 国际化字符串 |
| `fontKey` | `FontProvider` | Theme | 字体 |
| `stylesKey` | `StylesProvider` | Theme | 样式（shape/gradient/text/container/button/label） |
| `localImageKey` | `LocalImageProvider` | Theme | 本地图片（bundle 链） |
| `hudKey` | `HUDProvider` | UIKit | 加载指示器 |
| `toastKey` | `ToastProvider` | UIKit | Toast |
| `alertKey` | `AlertProvider` | UIKit | 弹窗 |

## 关键理解

1. Provider 存储是单例的、内存级的，不持久化
2. 必须在**使用功能之前**完成注册（通常在应用根入口）
3. 未注册的 Provider 不会崩溃，但对应功能无操作
4. `ConstKey` 的类型参数保证类型安全
5. 部分 Provider 之间有隐性依赖（如 HUD / Toast 需要 `topMost`），注册顺序建议保持稳定

## 关联
- [[namespace]] — Provider 通过 ConstKey + AppManager 实现
- [[../modules/uikit-system]] — Alert/HUD/Toast 细节
- [[../modules/theme]] — Theme 模块的 Provider 细节
