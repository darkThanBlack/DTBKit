# DTBKit — LLM 调用指南

> **源码基准**: `e2ec005` — 本文档基于此 commit 的 `Sources/` 生成。
> 更新时以 `git diff <此commit>..HEAD -- Sources/` 找出变更，只改受影响的文件，然后更新此处的 commit。

## 这是什么

DTBKit 是一个 Swift iOS 工具包，核心设计理念：

1. **命名空间隔离**：所有扩展通过 `.dtb` 访问，不污染全局命名空间
2. **链式 API**：引用类型支持流畅的属性链式配置
3. **Provider 模式**：通过依赖注入实现可替换的行为

## 核心约定

阅读本文档前，先理解以下固定模式。本文档所有 API 均遵循这些约定，不再逐处解释。

### 访问入口

```swift
// 实例扩展 — 任何遵守 DTB.Kitable/DTB.Structable 的对象
object.dtb.someMethod()

// 静态扩展 — 类级别方法
Type.dtb.someMethod()
```

### 拆箱规则

```swift
// DTB.Wrapper<T> — 非可选，用 .value
object.dtb.someProperty(.black).value  // → 原始对象

// DTB.Wrapper<T?> — 可选，用 ?.value
data.dtb.string()?.value  // → String?

// 直接返回 — Bool、Void 等不需要解包
string.dtb.isEmpty()  // → Bool
```

### 取值与构造

`.dtb(...)` 统一表示「从 dtb 命名空间取一个值」，构造和按 key 查找都用它：

```swift
// 值类型构造
CGRect.dtb(10, 20, 100, 50)
CGSize.dtb(square: 8)
UIEdgeInsets.dtb(all: 8)
NSError.dtb("message", code: 404)

// 主题 / 资源查找
UIColor.dtb("dtb.bg")
UIFont.dtb(size: 13.0, weight: .medium)
String.dtb("dtb.common.hint")
Bundle.dtb("DTBKitSportTheme")

// 字面量色值仍走语义名
UIColor.dtb.hex("#FF0000")
```

### 链式配置

```swift
UILabel().dtb
    .text("hello")
    .backgroundColor(.white)
    .value
```

### Provider

```swift
DTB.Providers.register(DTB.DefaultHUDProvider(), key: DTB.Providers.hudKey)
view.dtb.showHUD("loading")
```

## 文档结构

```
llms/
├── LLMS.md                    # 本文件，总入口
├── concepts/                  # 核心设计模式（先读这个）
│   ├── namespace.md           #   命名空间系统
│   ├── chain.md               #   链式语法与构造入口
│   └── provider.md            #   Provider 依赖注入
├── modules/                   # 按 subspec 组织的模块文档
│   ├── overview.md            #   模块依赖图与引入方式
│   ├── core.md                #   Core — DTB.app/console/ConstKey
│   ├── basic.md               #   Basic — Foundation / UIKit 扩展
│   ├── basic-types.md         #   Basic — 数值/时间/几何/转换
│   ├── basic-utilities.md     #   Basic — 格式化/缓存/可选值/高保真
│   ├── factory.md             #   Factory — 系统类型与 NSError 构造入口
│   ├── theme.md               #   Theme — 颜色/字体/图片/国际化
│   ├── theme-styles.md        #   Theme — 样式系统
│   ├── uikit.md               #   UIKit — 基础组件、容器、列表、文件浏览器
│   ├── uikit-system.md        #   UIKit — Alert/HUD/Toast/转场/导航/WebView
│   ├── map.md                 #   Map — 坐标系转换
│   ├── stream.md              #   Stream — gzip
│   └── third-party.md         #   Kingfisher/SDWebImage/ObjectMapper
├── quickref.md                # 按类型快速索引
└── ../CLAUDE.md               # DTBKit 开发者工作室（不要读这个来使用框架）
```

## 与其他文档的关系

| 文档 | 读者 | 用途 |
|------|------|------|
| `llms/` | LLM（调用方） | 查阅 API 契约和调用模式 |
| `README.md` | 人类开发者 | 项目概览和快速开始 |
| `DTBKit.wiki/` | 人类开发者 | 设计原理和使用指南 |
| gh-pages | 人类开发者 | jazzy 生成的 API 文档 |
| `Example/` | LLM + 人类 | 真实项目中的使用示例 |
| `CLAUDE.md` | LLM（开发方） | DTBKit 框架本身的开发 |

## 使用建议

- 先读 `concepts/namespace.md` 理解命名空间系统
- 根据需要的功能找到对应的 `modules/` 文件
- 遇到不熟悉的类型时查 `quickref.md`
- 想看完整调用示例时参考 `Example/Codes/` 目录
