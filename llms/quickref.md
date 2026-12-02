# 快速索引

## 我要操作 Foundation 类型

| 需求 | API | 文档 |
|---|---|---|
| 判空 / 去空白 | `str.dtb.isEmpty()` / `isBlank()` / `noBlank()` | [basic](modules/basic.md) |
| 正则 | `str.dtb.isMatches(_)` / `isRegular(_)` | [basic](modules/basic.md) |
| URL 参数 | `url.dtb.urlParams()` / `urlAppendParams(_)` | [basic](modules/basic.md) |
| JSON ↔ 模型 | `dict.dtb.jsonString()` / `jsonStr.dtb.json() as T?` | [basic](modules/basic.md) |
| 富文本拼接 | `"".dtb.attr.append(_, style)` | [basic](modules/basic.md) |
| UserDefaults | `UserDefaults.dtb.read/write(...)` | [basic](modules/basic.md) |
| Bundle 查找 | `Bundle.dtb("name")` | [basic](modules/basic.md) |
| 错误构造 | `NSError.dtb("msg", code: 404)` | [factory](modules/factory.md) |

## 我要操作数值类型

| 需求 | API |
|---|---|
| 安全转 Int / Double | `value.dtb.int().value` / `double().value` |
| 字符串转数值 | `"1.5".dtb.double()?.value` |
| 数值转字符串 | `1.5.dtb.string().value` |
| 取整 | `value.dtb.round(to: 2)` / `rounded(to: 2).value` |
| 秒 / 毫秒互转 | `value.dtb.sToMS()` / `msToS()` |
| 高精度小数 | `NSDecimalNumber.dtb("1.5")` / `num.dtb.plus(_)` |
| 设计稿适配 | `8.dtb.hf()` |

详见 [basic-types](modules/basic-types.md)。

## 我要操作时间

| 需求 | API |
|---|---|
| 时间戳构造 | `Date.dtb(s:)` / `Date.dtb(ms:)` |
| 取时间戳 | `date.dtb.s().value` / `ms().value` |
| 格式化 | `date.dtb.toString(config)` |
| 解析 | `"2026-12-02".dtb.toDate(config)` |
| 相对时间 | `date.dtb.toRelativeString()` |
| 日历运算 | `date.dtb.addingDay(1)` / `startOfDay()` / `isSameDay()` |

详见 [basic-types](modules/basic-types.md) 与 [basic-utilities](modules/basic-utilities.md)。

## 我要操作几何

| 需求 | API |
|---|---|
| 构造 | `CGSize.dtb(320, 480)` / `CGRect.dtb(0, 0, 100, 50)` / `UIEdgeInsets.dtb(all: 8)` |
| 安全值 | `size.dtb.safe()` |
| 内缩 / 外扩 | `size.dtb.margin(all: 8)` / `padding(all: 8)` |
| 等比 | `size.dtb.aspectFit(to:)` / `aspectFill(to:)` |

详见 [factory](modules/factory.md) 与 [basic-types](modules/basic-types.md)。

## 我要配置 UIKit 视图（链式）

```swift
label.dtb
    .text("hello")
    .font(.systemFont(ofSize: 13))
    .textColor(.black)
    .value
```

详见 [chain](concepts/chain.md)。

## 我要用 UI 组件

| 需求 | 类型 |
|---|---|
| 按钮 | `DTB.Button` + `setConfig/setShape/setGradient/...` |
| 容器 | `DTB.Container` / `DTB.ContainerView` |
| 文本 | `DTB.Label` / `DTB.EdgeLabel` |
| 形状 / 渐变 | `DTB.ShapeView` / `DTB.GradientView` |
| 富文本链接 | `DTB.LinkTextView` |
| 文件浏览器 | `DTB.FileBrowserView` + `PathBarView` / `FileListView` |
| 滚动缩放 | `DTB.ZoomScrollView` / `DTB.ReusableScrollView` |
| 自尺寸 | `DTB.SelfSizingGridView` / `DTB.SelfSizingFlowView` |
| 分段 | `DTB.SegmentView` / `SegmentCandy` |
| 表格 | `DTB.ContainerTableViewCell` |

详见 [uikit](modules/uikit.md)。

## 我要用系统交互

| 需求 | API |
|---|---|
| 弹窗 | `vc.dtb.showAlert(DTB.Alert(...))` |
| 加载 | `view.dtb.showHUD("加载中")` / `hideHUD()` |
| 轻提示 | `view.dtb.toast("完成")` |
| 导航栏 | `setupNavigatonBar(with: .init(title: "标题"))` |
| TabBar | `DTB.SystemTabBarController` / `DTB.CustomTabBarController` |
| WebView | `DTB.WebView` + `WebViewPlugin` |
| JS 桥 | `DTB.JSBridgeHandler` |

详见 [uikit-system](modules/uikit-system.md)。

## 我要配置主题

| 需求 | API |
|---|---|
| 初始化 | `DTB.ThemeManager.shared.setup(bundles:)` |
| 取颜色 | `UIColor.dtb("dtb.bg")` |
| 取字符串 | `String.dtb("dtb.common.hint")` |
| 取字体 | `UIFont.dtb(size: 13, weight: .medium)` |
| 取图片 | `UIImage.dtb.local("icon")` |
| 取样式 | `StylesProvider.createLabelStyle("key")` |
| 切换深色 | `DTB.ThemeManager.shared.update(colorMode: .dark)` |
| 切换语言 | `DTB.ThemeManager.shared.update(language: .en)` |

详见 [theme](modules/theme.md) 与 [theme-styles](modules/theme-styles.md)。

## 我要注册 Provider

```swift
DTB.Providers.register(DTB.DefaultHUDProvider(), key: DTB.Providers.hudKey)
DTB.Providers.register(DTB.DefaultToastProvider(), key: DTB.Providers.toastKey)
DTB.Providers.register(DTB.DefaultAlertProvider(), key: DTB.Providers.alertKey)
DTB.Providers.register(DTB.DefaultWindowProvider(window), key: DTB.Providers.windowKey)
DTB.Providers.register(DTB.DefaultSceneProvider(), key: DTB.Providers.sceneKey)
```

完整 Key 清单见 [provider](concepts/provider.md)。

## 我要用工具方法

| 需求 | API |
|---|---|
| 日志 | `DTB.console.log/error/assert` |
| 类型宽松转换 | `DTB.any.int/double/cgFloat` |
| 可选值兜底 | `value.dtb_or(default)` |
| 磁盘缓存统计 | `DTB.DiskCacheManager.shared` |
| 坐标转换 | `CLLocationCoordinate2D.dtb.getGCJFromWGS(_)` |
| gzip | `data.gzipped()` / `gunzipped()` |
| 反射 | `ReflectManager.shared.mirror(_)` |

详见 [core](modules/core.md)、[basic-utilities](modules/basic-utilities.md)、[map](modules/map.md)、[stream](modules/stream.md)。
