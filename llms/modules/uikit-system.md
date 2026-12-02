# UIKit — 系统交互

## Alert — 弹窗

### 数据模型

```swift
public struct AlertAction {
    public var title: String?
    public var handler: ((Self) -> Void)?
    public var extra: Any?
}

public struct Alert {
    public var title: String?
    public var message: String?
    public var actions: [AlertAction]
    public var extra: Any?
}

public struct AttributeAlertAction { /* title: NSAttributedString? */ }
public struct AttributeAlert { /* title / message: NSAttributedString? */ }
```

`Alert` / `AttributeAlert` 两套分离：一个是纯字符串，一个是富文本。

### AlertProvider 协议

```swift
public protocol AlertProvider {
    func showAlert(on viewController: UIViewController?, param: Any?)
}
```

`param` 是 `Any?`：`as? Alert` / `as? AttributeAlert` 走默认弹窗，`as? UIViewController` 则直接 present 自定义页面。

### 调用

```swift
// 静态：默认取当前 topMost
UIViewController.dtb.showAlert(param: DTB.Alert(
    title: "提示",
    message: "确定吗？",
    actions: [
        .init(title: "取消"),
        .init(title: "确定", handler: { _ in })
    ]
))

// 实例：指定弹出的 VC
vc.dtb.showAlert(DTB.Alert(title: "提示"))
```

### DefaultAlertProvider / DefaultAlertViewController

默认实现是居中卡片（仿 `UIAlertController(.alert)`），由 `ThemeManager` 之外显式注册：

```swift
DTB.Providers.register(DTB.DefaultAlertProvider(), key: DTB.Providers.alertKey)
```

## HUD — 加载指示器

```swift
public protocol HUDProvider {
    func showHUD(on view: UIView?, param: Any?)
    func hideHUD(on view: UIView?, param: Any?)
}
```

调用：

```swift
// 静态：可指定宿主 view
UIView.dtb.showHUD(on: view, param: "加载中...")
UIView.dtb.hideHUD(on: view)

// 实例链式
view.dtb.showHUD("加载中...")
view.dtb.hideHUD()
```

默认实现：

```swift
DTB.Providers.register(DTB.DefaultHUDProvider(), key: DTB.Providers.hudKey)
```

## Toast — 轻提示

```swift
public protocol ToastProvider {
    func toast(on view: UIView?, param: Any?)
}
```

```swift
UIView.dtb.toast("完成")
view.dtb.toast("完成")

DTB.Providers.register(DTB.DefaultToastProvider(), key: DTB.Providers.toastKey)
```

## 转场容器

三个 `open class` 模板：scrim、遮罩点击、自定义转场由基类负责，子类只填 `contentView`。

| 类 | 形态 | 可覆写 / 可读 |
|---|---|---|
| `BaseAlertViewController` | 居中缩放 | `contentView` / `maskTapView` / `maskTapEventHandler` |
| `BasePresentFitViewController` | 底部上滑、高度 fit 内容 | `contentView` / 遮罩点击 |
| `BaseSideBarViewController` | 左侧抽屉 | `contentView` / `widthRatio`（默认 0.85） |

配套动画与 presentation：

```swift
DTB.AlertAnimation
DTB.PresentAnimation
DTB.SideBarAnimation
DTB.AlertPresentationController
DTB.AlertTransitioningHandler
```

## 导航与页面结构

### SimpleNavigationBar

```swift
setupNavigatonBar(with: DTB.SimpleNavigationBar.Config(
    theme: .pure,           // .pure / .gradient / .clear
    title: "标题",
    leftStyle: .pop,        // .pop / .dismiss / .popAndDismiss
    rightStyle: .more,      // .more
    popHandler: nil,
    dismissHandler: nil,
    moreHandler: nil
))

navigationBar.update(with: config)
navigationBar.getStatusBarStyle()     // → UIStatusBarStyle
```

协议：

```swift
public protocol CustomNavigationBar
public protocol CustomNavigationBarHandler
public protocol SimpleNavigationBarHandler: CustomNavigationBarHandler where BarType == DTB.SimpleNavigationBar
```

`BaseViewController` 已遵循 `SimpleNavigationBarHandler`。

### TabBar

```swift
// 系统模式
let tab = DTB.SystemTabBarController()
tab.setupTabBar(tabBarData)
tab.setupTabBarItems(items)

// 自定义模式
let custom = DTB.CustomTabBarController(customTabBar: bar)
custom.setupTabBar(tabBarData)
custom.setupTabBarItems(items)
custom.setCustomTabBarHidden(true, animated: true)
```

数据协议：

```swift
public protocol TabBarData
public protocol TabBarItemData
public protocol CustomTabBarProvider: UIView
```

模型：`DTB.TabBarModel` / `DTB.TabBarItemModel`。

## WebView

### DTB.WebView

```swift
let webView = DTB.WebView()
webView.loadURL("https://example.com")
webView.register(plugin)
webView.remove(identifier: "plugin.id")
webView.plugins     // [WebViewPlugin]
```

### WebViewPlugin

```swift
public protocol WebViewPlugin: AnyObject {
    var identifier: String { get }
    var priority: Int { get }
    func didMoveToSuperview(in webView: WKWebView)
    func didMoveToWindow(in webView: WKWebView)
    func willMoveToSuperview(_ newSuperview: UIView?, in webView: WKWebView)
    func shouldAllowNavigation(_ action: WKNavigationAction, in webView: WKWebView) -> Bool
    func shouldAllowNavigationResponse(_ response: WKNavigationResponse, in webView: WKWebView) -> Bool
    // 其余 WKNavigationDelegate 生命周期回调
}
```

内置插件：

```swift
DTB.EmptyPageWebPlugin
DTB.MJRefreshWebPlugin
DTB.ProgressWebPlugin
DTB.SystemAlertWebPlugin
DTB.SystemHUDWebPlugin
DTB.TerminateWebPlugin
DTB.TitleWebPlugin
DTB.UserAgentWebPlugin
```

### JSBridge

```swift
public protocol JSBridgePlugin {
    static func funcName() -> String
    associatedtype ParamsType: Codable
    static func receiveCall(_ controller: UIViewController?, view: WKWebView?, params: ParamsType?, callback: ((_ result: Any?) -> Void)?)
}

let handler = DTB.JSBridgeHandler(inject: controller, view: webView)
handler.register(receive: MyPlugin.self)
handler.callTest()
```

`DTB.JSBridgeVO` 提供 JS 侧的 `success` / `message` / `code` / `result` 结构。`JSBridgeHandler` 依赖 `WKWebViewJavascriptBridge`，该模块不存在时不可用。

## 关联

- [[uikit]] — 组件与视图
- [[../concepts/provider]] — Provider 注册
