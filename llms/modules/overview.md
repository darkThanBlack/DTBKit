# 模块总览

## 依赖关系

DTBKit 通过 CocoaPods subspec 拆分，每个 subspec 是一个独立编译单元；模块之间用 `canImport(DTBKit_Xxx)` 判断依赖是否就位。

```
Core ──► Basic ──┬──► Kingfisher
  │              ├──► SDWebImage
  │              ├──► Map
  │              ├──► Stream
  │              └──► UIKit ──► Web
  ├──► Theme ────┘
  ├──► ObjectMapper
  └──► SportTheme（资源包）
```

| 模块 | 依赖 | 内容 |
|---|---|---|
| `DTBKit/Core` | — | `DTB` 命名空间、`Wrapper`/`StaticWrapper`、`ConstKey`、`AppManager`、`ConsoleManager`、`Providers`、可选值校验 |
| `DTBKit/Basic` | Core | Foundation / UIKit 扩展、数值与时间转换、格式化、磁盘缓存、高保真、窗口与场景 Provider |
| `DTBKit/Theme` | Core | 颜色 / 字体 / 字符串 / 图片 Provider、样式模型、`ThemeManager` |
| `DTBKit/ObjectMapper` | Core + ObjectMapper | `TransformType` 实现 |
| `DTBKit/Kingfisher` | Basic + Kingfisher | 远程图片 / 设图 / 缓存 Provider |
| `DTBKit/SDWebImage` | Basic + SDWebImage | 同上，SDWebImage 实现 |
| `DTBKit/Map` | Basic | WGS-84 / GCJ-02 / BD-09 坐标转换 |
| `DTBKit/Stream` | Basic | gzip 压缩 / 解压 |
| `DTBKit/SportTheme` | — | 资源 bundle（colors / strings / styles / 字体 / 图片） |
| `DTBKit/UIKit` | Basic + Theme + SportTheme + SnapKit + Toast + MJRefresh | 基础组件、容器、列表、FileBrowser、Segment、滚动与缩放、自尺寸布局、导航 / TabBar、Alert / HUD / Toast、转场 |
| `DTBKit/Web` | UIKit + WKWebViewJavascriptBridge | WebView、JSBridge、WebPlugin |

## CocoaPods 引入

```shell
# 全量
pod 'DTBKit'

# 按需（subspec 写法）
pod 'DTBKit/Core'
pod 'DTBKit/Basic'
pod 'DTBKit/Theme'
pod 'DTBKit/UIKit'
pod 'DTBKit/Web'
pod 'DTBKit/Map'
pod 'DTBKit/Stream'
pod 'DTBKit/Kingfisher'
pod 'DTBKit/SDWebImage'
pod 'DTBKit/ObjectMapper'
```

SwiftPM / Carthage 目前不作为首选分发方式。

## 文档索引

| 模块 | 文档 |
|---|---|
| Core | [core](core.md) |
| Basic — Foundation / UIKit 扩展 | [basic](basic.md) |
| Basic — 数值 / 时间 / 几何 / 转换 | [basic-types](basic-types.md) |
| Basic — 格式化 / 缓存 / 可选值 / 高保真 | [basic-utilities](basic-utilities.md) |
| Factory | [factory](factory.md) |
| Theme | [theme](theme.md) · [theme-styles](theme-styles.md) |
| UIKit — 组件 | [uikit](uikit.md) |
| UIKit — 系统交互 | [uikit-system](uikit-system.md) |
| Map | [map](map.md) |
| Stream | [stream](stream.md) |
| 三方库 | [third-party](third-party.md) |
