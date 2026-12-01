# DTBKit

## 项目信息
- 项目路径: /Users/admin/Documents/github/DTBKit
- 仓库: https://github.com/darkThanBlack/DTBKit
- Swift 5.0+, iOS 12.0+, XcodeGen + CocoaPods

## LLM 调用文档
- 主入口: `llms/LLMS.md`
- 这是给**使用 DTBKit 作为依赖**的 LLM 查阅的文档
- 本文件（CLAUDE.md）是 DTBKit 开发者的工作室，不要混用

## 用户偏好
- 语言: 中文
- **LLM 产出的代码，除文件头注释外，不允许有任何注释**（包括行内注释、文档注释、`// MARK`）

## 主题资源约定

### dtb. 前缀
- 所有主题 json（`colors` / `string_*` / `*_style`）的顶层 key 统一加 `dtb.` 前缀
- 业务自己的 key 避开 `dtb.` 开头
- 主题 key 一律写完整字面量（含 `dtb.` 前缀），禁止 `"dtb." + 变量` 拼接——拼接让 `theme_audit.sh` 无法静态识别
- 图片名（xcassets）按来源优先级取首个命中；字体名（ttf/otf）同名只注册一次，均不加前缀
- `hud01/hud02.json` 是 Lottie 动画、`Assets.xcassets/**/Contents.json` 是 Xcode 资源目录，均不加前缀

### bundle 链
- `ThemeManager.bundles` 为应用顺序：列表越靠后优先级越高（后覆盖）
- 必须显式包含 `Bundle.main`，否则主工程资源不参与
- 颜色 / 字符串 / 样式：正序遍历，后写入覆盖先写入
- 字体只注册一次，同名忽略；图片按来源优先级，主题链仅兜底
- `reloadData()` 顺序不变：颜色 → 字符串 → 字体 → 样式（样式解析时立即查颜色）

### 审计
- `Scripts/theme_audit.sh` 审计：1) 无人调用的死 key 2) 跨 json 同名 key（后覆盖风险）

## 便捷初始化与重载规范

适用于 `Type.dtb(...)` 这类匿名构造入口（`DTB.StaticWrapper` + `callAsFunction`），以及所有同名重载。

### `callAsFunction` 作为取值入口

- `Type.dtb` 本身是 `DTB.StaticWrapper<Type>` 实例，实现 `callAsFunction` 后可直接调用：`UIEdgeInsets.dtb(all: 8)`
- `.dtb(...)` 统一表示「从 dtb 命名空间取一个值」，构造与按 key / 路径查找都用它：
  - `UIColor.dtb("dtb.bg")` 查主题 key；`UIColor.dtb.hex("#FF0000")` 仍走语义名，字面量色值不匿名
  - `Bundle.dtb(SomeClass.self)` / `Bundle.dtb("name")`
- 调用语法只匹配 `callAsFunction`，不会回落到同名具名方法（`hex` 等不受影响）
- Provider 协议实现层（`ColorProvider.create` / `FontProvider.create` / `StringProvider.create` / `LocalImageProvider.create` / `StylesProvider.create*Style`）不是 `StaticWrapper` 入口，保持 `create` 命名
- 标签原样保留，`callAsFunction` 只省掉方法名，不改变重载区分方式

### 重载约束

1. **位置参数（无标签）重载必须全参数，禁止默认值**
   - 否则新增一个参数更少的重载时，旧调用点会静默改投（Swift 优先选择不需要默认参数的候选），编译不报错
2. **同参数个数的重载不得并存可隐式互转的类型**
   - `CGFloat` / `Int` / `Double` 并存时，字面量调用 `dtb(8)` 会在新增重载后改投
   - `FixedWidthInteger` / `BinaryFloatingPoint` 之间没有隐式转换，可以并存（`Date.dtb(s:)`）
3. **语义不同用标签或方法名区分，不靠重载解析**
   - 单位：`Date.dtb(s:)` / `Date.dtb(ms:)`
   - 来源：色值 `hex(_:)` vs 主题 key `create(_:)`
4. **新增重载不得改变已有调用点的解析结果**（提交前确认）

### 适用文件

`Sources/Basic/Factory/` 下六个工厂（`UIEdgeInsets` / `CGSize` / `CGRect` / `NSRange` / `Date` / `NSError`）全部以 `callAsFunction` 提供；`NSDecimalNumber.dtb(_:)`、`UIFont.dtb(size:weight:name:)`、`UIFont.Weight.dtb(_:)` 同为构造入口，遵循同一组约束。查找型入口（`UIColor` / `String` / `UIFont` / `UIImage` / `Bundle`）同样以 `callAsFunction` 提供；Provider 协议实现层的 `create*` 保持不变。


## 进行中的组件设计

### SelfSizingGridView（阶段一，已完成）
- **目标**：通用「自身尺寸 == contentSize」的网格容器视图，ring 项目 `TouristStatGridView` 的进化结果。
- **命名**：`SelfSizing` 前缀 + 布局中间词 + `View` 后缀；`Grid` = 容器均分列宽。后续 `SelfSizingFlowView`（流式）/ `SelfSizingWaterfallView`（瀑布流）。
- **无 collection / 无离屏复用**：`self.height` 全展开 ⟂ 离屏回收，故彻底抛弃 collectionView + 复用池；先期仅裸 `update(items:)` 接口（快照），业务在 map 闭包里决定「同 index 返回什么 / 是否复用缓存实例」，框架不缓存、不 diff、不 configure。数据入口是否补 `dataSource` 共存见课题 6。
- **接口**：`update(items: [UIView])`（换数据）/ `update(config:)`（换参数），都触发 `relayout()`（对内 `setNeedsLayout` + 对外 `invalidateIntrinsicContentSize`）。
- **item 契约**：item 采用「适应给定 frame」——容器给定 frame，item 内容在其内自适应；预设尺寸（列宽/itemHeight）是「内容上限」，低了压缩/截断、高了留白；item 内部不得用 required 固定尺寸约束，可伸缩用低优先级。
- **尺寸**：模式由 item 尺寸推导——`itemHeight` 固定 → 横排（`intrinsic = (noIntrinsicMetric, gridHeight)`）、`itemWidth` 固定 → 竖排（`intrinsic = (gridWidth, noIntrinsicMetric)`）、双固定 → 换行（`intrinsic = (noIntrinsicMetric, cachedHeight)`）。均分模式撑开轴总长公式法（不依赖给定轴实值、无需 invalidate）；换行模式副轴总长依赖主轴，用 `cachedSize` 收敛（同 Flow）。
- **布局**：均分模式在 `layoutSubviews` 里对均分轴求 `itemLength = (给定轴 - (per-1)×间距) / per`，横排 `index % per`/`index / per`、竖排 `index / per`/`index % per` 定位；换行模式逐项排、超界换行。
- **配置**：`SelfSizingGridConfig` 五参数 `itemWidth`/`itemHeight`（`nil`=均分、非 nil=固定）/`itemsPerLine`/`lineSpacing`/`itemSpacing`，字段 `var`；模式由「哪个非 nil」推导，不单设 axis；clamp（`max(1,...)`）在消费点不在 init。
- **示例**：`DTB.GridDemoItem`（UIView，非 cell，存于 `Sample/Gallery/Grid/`）；`SGGridViewController`（Sample 画廊页）直接 `grid.update(items: data.map {...})`。
- **存放**：`Sources/UIKit/Classes/View/Collection/`。


### SegmentView / SegmentCandy
- **切换 item 的待定决策**（记录待议，勿拍脑袋下结论）：
  - 是否重新 `add/remove` child view：目前靠 `pageView(at:)` 缓存 + `isHidden` 保活，不 remove；是否应改为 remove/add 尚未定论。
  - 是否重新触发 VC 生命周期：`addChild` 在 `pageFor` 首次走一次，`didMove(toParent:)` 延迟到 `willShowPageAt` 用 `movedIndexes`（index 为 key）保证只触发一次——`movedIndexes` 有「泄露实现细节 + index 随 `childPages` 变化错位」两个问题，应改为按 child VC 身份记录，或直接理顺 reload 时是否需重新 `addChild`。

### Sample 画廊
- **颜色收束**：Sample 内部颜色一律经 `DTB.SampleDepends` 写死 HEX（`UIColor.dtb.hex("…")`），不走 `.dtb(...)`——画廊自身 UI 不随当前 mode 变化；值对应 `SportTheme/colors.json` 的 light 值。
- **目录**：`Sources/UIKit/Sample/Gallery/` 下按 json/资源拆子文件夹，每个 SG VC 展示一类资源：`Button` / `Label` / `Color` / `I18N` / `Font` / `Shape` / `Gradient` / `Container` / `Text`。
- **组件 demo 页**：`SGGridViewController`（Grid）/ `SGFlowViewController`（Flow）已从 Labs 迁入画廊，命名对齐画廊 `SG<Name>ViewController` 规范；demo item 视图 `GridDemoItem` / `FlowDemoItem` 亦随页迁入 `Sample/Gallery/{Grid,Flow}/`（离开 `Classes/View/Collection/`）；demo 页最外层统一「scrollview + stackview」包裹——内容超长可滚、未来头部加说明 label 无需动约束。
- **已暴露的读入口**：`ThemeManager.debugSnapshot`（internal）聚合 colors / strings / fonts / styles，供 SG 页直接读解析结果。
- **数据源结论（重要）**：画廊**只读内存值**（manager 暴露的解析结果），不直接读原始 json——渲染只能来自解析结果，且 Sample 自己解析会绕过 `friendlyParser` / auto-dark 等继承兜底逻辑，造成「画廊显示与真实渲染分叉」。凡内存里缺、但要展示的（如 i18n 多语言），应下沉到对应 manager 补全，而非在 Sample 读 json；原始 json 的「源视图」作为独立 tab 按需再做。
- **i18n 表头**：`mapper` 为 key → language → string 的多语言结构，`SGI18N` 按 `LanguageMode.supported` 展示多列并高亮当前语言；`string_en.json` 缺失时该列为空。
- **style 展示**：`Shape` / `Gradient` / `Container` / `Label` 已实现——从 `ThemeManager.debugSnapshot.styles` 取 `shape_style` / `gradient_style` / `container_style` / `label_style`，各自用 `ShapeView` / `GradientView` / `ContainerView` / `Label` 垂直遍历展示（一对一的专用控件）；shape 无 fill/stroke 时预览补一个 theme 填充以便观察圆角。
- **待实现（空壳）**：`Text`（`text_style.json`）仍是占位 VC——`TextStyle` 没有一对一专用控件（只是 font+color，落到系统 UILabel），是否单独做展示页待定。
- **组件 demo 页（Label / Button）**：已从空壳补全——上半「布局展示」（参数一致、约束不同：只约束位置 / 内容撑开 / 压缩折行 / 拉长，4 种各一），下半 `Label` 读 `label_style.json` 解析、`Button` 展示业务能力（纯文本 / 纯图片 / 自定义间距 / image 4 方向 / 主轴高度大于小于文字）。`button_style.json`（15 key）的解析展示仍待定（`ButtonStyle` 含 state/title/image 等 data 属性，见课题 3）；`label_style.json` 尚未创建，故 Label 解析部分仍空。

### Alert / Present 转场容器
- **转场容器基类（Base 前缀）**：`BaseAlertViewController`（居中缩放）/ `BasePresentFitViewController`（底部上滑、高 fit content）/ `BaseSideBarViewController`（左滑抽屉、`widthRatio`）。都是 `open class` 模板：scrim + 遮罩点击 + 自定义转场由基类负责，子类只填 `contentView`（背景/圆角/排版）。`Base` 前缀强调「继承我、别直接 new」（裸 new 得空卡），与 `BaseViewController` 命名对齐。
- **数据层（struct）**：`Alert`/`AlertAction`（字符串）与 `AttributeAlert`/`AttributeAlertAction`（富文本）两套分离，各带 `extra: Any?`。分离理由：`title`（数据）与 titleLabel 的具体属性（样式）是两个维度，`NSAttributedString` 只是把两者合一「简化」；未来应下沉为 `title` + `textStyle`/`labelStyle` 分离（后话）。
- **入口收束到 VC**：`UIViewController.dtb.showAlert(on:param:)`（静态，`on` 可选源 VC）+ `vc.dtb.showAlert(param)`（实例），统一走 provider。
- **provider 契约（`Any` + `if as`）**：`AlertProvider.showAlert(on:param:)`，`Any` 参数 + `if as` 分发——`as? UIViewController` 兜底自定义形态（业务自建「标题+自定义 view+按钮」VC 直接 present）、`as? Alert` / `as? AttributeAlert` 默认 alert。`Any` 是「可插拔 provider」的开放契约：`Alert` 锁不住所有业务形态，provider 自己 `if as` 收窄；框架糖层（若要）应保持强类型，不把 `Any` 泄漏到糖。
- **默认实现一一对应**：`DefaultAlertProvider` ↔ `DefaultAlertViewController`（居中卡片，仿 `UIAlertController(.alert)`），一个 provider 实现对应一个业务 alert VC；换 provider 即换对应 VC。VC 数据入口 `Any?`（`if as` 分发 `Alert`/`AttributeAlert`），固定布局（卡片 `Container` + stack 包裹，title/message 用 `Label` 常驻 + `isHidden` 切换、buttons 动态重建），`update(creater:)` 可换数据；`init(creater:)` 仅为 buttons 布局方便。

### FileBrowser（纯 UI 文件浏览器 + 面包屑路径条）
- **来源**：复刻 `XMTool/XMBundleL1/UIKits/Bundles/View/ScrollableNodesView.swift`（面包屑路径条）+ 云盘选文件（`XMBusiness/HomeSchool/Swift/Homework/CloudFiles`）与 `XMBundleLN/Media`（模型/行/导航）。**只借需求，不借形状**：原型把选中态写进 model（`XMCloudFile.isSelected`）、用 `copy()` + 值比较当身份、上限与锁定双闸分散、分页态塞进 model、路径栈与面包屑同源却无身份概念，这些问题全部在框架层解决。
- **落位**：`Sources/UIKit/Classes/View/FileBrowser/` —— 契约 `FileNode.swift` / `FileBrowserProtocols.swift`；纯逻辑 `FilePathStack.swift`；组件 `PathBarView.swift` / `FileListView.swift` / `FileBrowserView.swift` / `FileRowView.swift` / `FileBrowserCells.swift`；依赖收束 `FileBrowserDepends.swift`。demo 在 `Sample/Gallery/FileBrowser/`（`FileBrowserMockProvider` + `SGPathBarViewController` / `SGFileBrowserViewController`，已挂画廊 PathBar / FileBrowser 两页）；另有**真沙盒版** `FileBrowserSandboxProvider`（`FileManager` 列 `Documents`，后台 IO + 缓存 + 过期回调丢弃）+ `SGSandboxFileBrowserViewController`（已挂画廊 Sandbox 页，点文件走系统 `QLPreviewController` 预览，带「写入 / 清空示例文件」按钮——写的是真文件，不是 mock 节点）。
- **命名**：**不用 `Crumb` 前缀** —— 仓库里 `DTB.Crumb1/Crumb3` 已被占用表示「列表行模板」，路径条改叫 `DTB.PathBarView` + `PathNode`，避免指代冲突。
- **职责切分（本轮定稿）**：三种输入性质不同，边界在此 —— ① **路径是同步且确定的**：`FileBrowserView.update(paths:)` 一把喂进来（上层知道自己在哪几层、每层叫什么）；② **内容是异步的**：`FileBrowserView` 拿当前路径去问 `FileBrowserDataSource.nodesOf(_:completion:)`，回调回来才刷列表（中间显示 loading 文案，回调是空数组则显示 empty 文案）；③ **事件只报「第几项」**：点行 / 点面包屑都上抛，换不换路径由上层决定（它再喂一次 `update(paths:)`）。三个组件的出口（`PathBarDelegate` / `FileListViewDelegate`）在这里被收成一个 `FileBrowserDelegate`。
- **它仍然不组织 node**：不推栈、不缓存某层内容、不知道下一层是哪一层 —— 那是数据源实现里的事。示例装配见 `SGFileBrowserViewController`（路径栈 + 一个 `FileBrowserDataSource` 实现 = 一个浏览器的全部业务）。
- **数据源 = 路径 → 内容（异步）**：`fileBrowser(_:nodesOf:completion:)`，收「从根到当前层的整条路径」，答「末端这一层的内容」。契约三条：**必须主线程回调**（框架直接刷 UI）、**空数组 = 这一层确实没内容**（不是「还没加载」）、**缓存命中可以同步回调**。框架侧用**请求序号**（`requestToken`）丢弃过期回调 —— 来回快速点击 / 改路径后再回来，不会渲染出旧路径的内容。
- **三态只用一句文案**：`show(stateText:)` 里 `nil` = 有内容（显示列表），否则列表藏起来、居中显示这句话（`stateLabel`）。列表与文案同在一个垂直 `.fill` 的 `contentStack` 里，藏掉一个剩下的自然占满 —— 于是不需要枚举、不需要单独的 emptyView/indicator。文案走 `FileBrowserDepends.loadingText()` / `emptyText()`（`dtb.file.browser.loading` / `.empty`）。
- **`willSelectPath` = 「不可进入」的唯一表达方式**：**`FileNode.isLocked` 已删**（连同行视图的压暗、点击短路）—— 「哪些路径进不去」是业务规则，不是节点属性。框架在**路径类操作**上调用它：面包屑任一祖先项 + 列表里的**文件夹行**；返回 false 则这次点击整个作废（不上报事件、不换路径、不请求数据源，提示由业务在那个方法里给）。**文件行不上闸**（它不是路径，走 `didSelectAt`；要「点了没反应」业务不做事即可）。默认实现返回 true，不关心的业务一行都不用写。
- **协议分层（两层节点）**：`PathNode`（只 `nodeID` / `nodeName`）← `FileNode`（+ `nodeKind` / `nodeSize` / `nodeIconToken`，可选项全有默认值）。身份是 `nodeID: String`，三条硬契约：**全局唯一** / **跨 reload 稳定** / **禁用展示名当 id**。`[any FileNode]` 喂 `[any PathNode]` 处套 `PathNodeBox` 具体类型 —— 不赌 existential 集合的隐式向上转换。
- **id 契约的兜底在框架**：数据源是外面写的，`FileBrowserView` 在收到 nodes 后统一 `sanitize`（id 为空 / 同层重复 → `DTB.console.error` + 丢弃该行，宁可少一行也不允许同一 id 指两行）。跨层重复需要全局 node 表，那是上层的事，框架不越界。
- **范围收敛：只管浏览** —— 没有选中态、没有上下拉刷新、没有分页。选择 / 分页一律不进框架：业务在 `didSelectAt` 里自己做。
- **节点不带 `subNode: [Self]` 树（与 `XMCloudFile` 的关键分歧）**：原型把子节点存进 model，于是「空文件夹」与「还没加载」不可区分（只能用 `pageParams` 之类的旁路字段补），且要往 UI 已经持有的对象里回写子数组。框架改成**查询式**：数据源回答「某节点下有什么」，节点自身不持子树。编译器实测 `var subNode: [Self]` 的两条硬约束：① 该类型**必须 `final`**；② 子节点**必须与自身同型**（`[any TreeNode]` 不满足 `[Self]`）。树仍在框架允许范围内 —— final 类树模型写 3 行即可接入。
- **依赖收束**：只收「文案 / 颜色 / 图片」这类**随主题变化**的东西（`DTB.FileBrowserDepends`，仿 `DiskUsageDepends`）；**尺寸与字号就地写字面量**（图标盒 32 / 圆角 8 / 图标 17 / 箭头 12 / 行留白 16 / 标题 15 / 副标题 12 / 行高下限 36 / 状态文案 13）—— 它们跟着布局走，收进 Depends 反而看不出对应关系。默认图标是 SF Symbol（iOS 13+，低版本 nil 降级）。
- **列表承载 = UITableView（但只是承载）**：`FileListView` 是**哑组件** —— 给什么画什么，吃 `[any DTB.FileNode]`、报「第几行」，`IndexPath` / cell 一概不外露；行高自适应（`rowHeight = .automaticDimension` + `dtb.plain` 铺的预估行高，`separatorStyle = .none`）。换承载（`ReusableScrollView` / SelfSizing 单列）只需重写这一个文件。
- **行视图 = `Crumb1` + 左侧图标盒**：结构 `H[iconBox | V[title, detail] | spacer | rightImage]`，**照 `Crumb1` 来写**（同款 stacks + `spacer()` + `edges` 铺满 + 只给 `leftStack` 低压缩阻力，只用原生 API + SnapKit），不另起一套约束。文字块给 `>= 36` 的高度下限 —— 文件夹没有副标题，靠它跟文件行一样高。尾部箭头**不用 `isHidden`**（它是带固定尺寸的 arranged subview，隐藏有约束冲突的坑），而是把 `image` 置空：文件行照样占着槽位，长名截断线一致。标题一行中间截断（文件名语义），要折行把 `numberOfLines` 改 0。
- **路径条（`PathBarView`）的减法清单**（已由用户手改定型）：
  - **永远从左至右**：不做「元素少时均分铺满」（对标 `DefaultSegmentHeader`，删掉它那条 `.fillEqually` 分支）。只有一种布局模式 ⇒ 不必按内容宽切换约束、不必自己量宽，只留一条 Auto Layout 约束链（`contentLayoutGuide` / `frameLayoutGuide`）。
  - **两端渐隐是两个固定覆盖层**（`self` 的子视图、scrollView 的兄弟，不参与滚动），职责只是**提示「末端还有可滑动内容」**，所以固定常驻即可 —— 不按滚动位置逐帧算，也不判断有没有溢出；形态可换成切图（改 `FadeView` 一处）。首尾留白 = 渐隐宽 = 同一个 `contentInset` 常量，于是「滚到任一端时首/末项恰好落在渐隐之外」由构造保证。**别改用 `scrollView.layer.mask`**：scrollView 的 `bounds.origin` 就是 `contentOffset`，mask 的 frame 会被解释进内容坐标、随滚动漂走（实测会把右半屏内容整片抹掉）。
  - **条高靠 `intrinsicContentSize` 定死，宽度交给外部**：`UIStackView` 的 `intrinsicContentSize` 是 `(-1, -1)`，且 stack 用 `.center` 对齐 —— 内容高度**不会**回传到 stack / self 上，只留 `>= 36` 兜底的话「条该多高」会退化成外部约束系统的歧义解（实测：`FileBrowserView` 列表为空、只剩一句状态文案时，条被拉去占满剩余空间）。故 `intrinsicContentSize` 取「`arrangedSubviews` 拟合高最大值」与 `36` 的较大者，`reload()` 里 `invalidateIntrinsicContentSize()` 失效，并给自身垂直 hugging `.defaultHigh` 压住同层兄弟。仍然没有 `setNeedsLayout` / `layoutSubviews`。
  - **要不要滚只看「内容宽 vs 视口宽」**：`update(items:)` 里用 `stack.systemLayoutSizeFitting` 算出内容宽（+ 首尾留白），宽于视口才滚到末尾，**每次喂数据都对齐到当前层**（上游重排本身就意味着数据刷新过）。`cachedIDs` / `isGrown` 已删 —— 变长变短跟「滚到末端」没关系；`FilePathStack.isExtension` 也删了（只有路径条一个消费者）。不读 `scrollView.contentSize`（它只在 scrollView 自己的布局回调里结算，加子视图也不会标脏，实测会读到「少了一项」的旧值，短 77pt = 末项 + 一个分隔符）。视口未知（还没布局）时不滚，不猜 offset。
  - **命中判定走 `stack.arrangedSubviews` 的几何命中**（平行的 `itemViews` 数组已删）。**已知问题（待修）**：分隔符也是 `arrangedSubviews` 一员，`isUserInteractionEnabled = false` 只挡 hitTest、不挡几何命中，而它的 `tag` 默认 **0** → 点两个面包屑之间的「›」会命中 index 0，直接跳回根。修法：`guard let label = view as? UILabel else { return }`（或给分隔符 `tag = -1`）。
  - 参数不开放给业务：`PathBarConfig` 已删，形态常量就地字面量（首尾 16 / 最小高 36 / 最大项宽 200 / 分隔符 9×12 / spacing 6）。
- **已实测（模拟器截图，路径条那轮）**：路径条溢出 → 首帧就滚到末尾（当前层强调色贴住右留白）+ 左侧渐隐；短路径（装得下）两端看不见渐隐；长名中点截断。列表侧的空态 / loading / 异步 / `willSelectPath` 这一轮**尚未验证**（数据源 mock 里 `fakeDelay = 0.35` 用来肉眼观察 loading 文案）。
- **文档同步**：`llms/modules/uikit.md` 的 PathBar / FileBrowser 一节按本轮 API 重写；上一条「Crumbs 系列」还列着已删的 `Crumb2` / `CrumbsView` / `CrumbsTableViewCell` / `CrumbsSampleView`（那是另一条线在改的内容，未动）。

## 研究课题

### 1. 页面结构相关
- 如何在 `BaseViewController` 里实现 `StatusBarStyle` 受 `NavigationBar` 驱动
- `Config.Themes` 的具体实现处理
- 根据导航栏视觉内容推测出 `statusBarStyle`

### 2. Demo 展示设计
- 如何设计更好的 demo 展示，能够直观展示现有框架内容和能力，并调试视觉问题

### 3. Button 状态配置重构
- `DTB.Button` 的 `config` 和 `match` 在实现自动点击变暗效果时体现出局限性，如何重构
- 当 style 来到 label 和 button 层面时，不可避免地需要决定 style 是否包含比如 title, image 这些 data 层面的属性

### 4. 页面恢复 / VC 结构范式
- 用自研恢复系统替代系统 `shouldRestoreApplicationState` 及相关 API（`UIStateRestoration` / `UIViewControllerRestoration`）
- 第一步：调整现有 VC 结构范式，使导航/层级可被描述与重建；画廊展示区 item VC（`SegmentCandy` 承载）作为该范式的探索者

### 5. Segment 布局与交互
- **空间富余时 header/headerItem 的处理**：item 保持固有宽度，富余空间分配策略——1) 均分进间隔（`.equalSpacing` / `.equalCentering`，二者在 item 宽度不一时视觉不同）；2) 间隔不变、整体打包：居左 / 居中 / 居右。首/尾内部 padding 也有业务价值，需明确 padding 与「居中/打包」的交互（padding 是最小下限 floor，还是居中时忽略）。结论：`.fillEqually`（改 item 自身宽度）是唯一会压出省略号的分支，应从策略集剔除；`needsScroll = totalContent > bounds.width` 对「平铺」判据正确。滚动分支无富余空间，固定间隔 + 打包 + 滚，padding 语义变为 `contentInset`。
- **pageContent 约束叠加（已修复）**：`SegmentView.showPage(at:)` 切换页面时旧 page 只 `isHidden = true`，其 edges 约束并未 deactivate，会在同一 container 上随切换逐次累加（已确认会引发约束冲突，但并非 header 被拉伸的根因）。**修复**：page 登记项收敛为 `private struct Page { var view: UIView?; var constraint: Constraint? }`，`pageViews: [Page]` 按 index 平行存（取代「`[UIView?]` + 字典」两套账）；`v.snp.makeConstraints` 闭包里用 `let con = make.edges.equalToSuperview()` 捕获**单个** `Constraint`（其 `layoutConstraints` 内含 top/left/right/bottom 四条，`deactivate`/`activate` 一次作用四条）登记，切走 `deactivate()`、切回 `activate()` —— 任意时刻只有当前页的 edges 约束 active。不动 `isHidden` 保活语义（view 留在层级里），故与下方「是否重新 add/remove child view」的待定决策解耦。
- **header 计算同时适应 autolayout / frame**：header 高度走 autolayout（`intrinsicContentSize` / SnapKit 约束），但宽度/滚动判断却在 `layoutSubviews` 里用 `bounds.width` 手动量 item 宽度（frame 思维）；两种布局范式的边界与职责如何划分、如何在一个组件里共存（尺寸用 autolayout 求、滚动阈值用 frame 手动算，是否要统一成一种）。
- **header 与 pageContent 的相对位置/布局自定义**：当前 `reloadData()` 硬编码 header 在顶（top/left/right）、pageContainer 在 header 下（top=header.bottom, left/right/bottom）；需支持 header 位置（顶/底/侧）、pageContent 边距、header 高度（intrinsic vs 固定）、是否允许外部自定义 header 布局。

### 6. SelfSizing 系列（网格家族）
- **BaseSelfSizingView（基础设施）**：把 Flow 的 `cachedSize` + `layoutSubviews` 收敛提取成通用基类（`Sources/UIKit/Classes/View/BaseSelfSizingView.swift`）。子类只实现 `layoutInferSize(by:)`（布局子视图 + 返回 inferSize；依赖轴无效返回 `cachedSize` 表示本次不算、不收敛）；基类 `layoutSubviews` 调它、缓存，结果变化且 `!translatesAutoresizingMaskIntoConstraints` 时才 `invalidateIntrinsicContentSize` 收敛。TAMIC 判断放 `layoutSubviews` 每次实时判断（业务改 TAMIC 晚于 init，不能缓存）。入口两个：`refreshAndRelayout()`（立即重算 + 触发，避免 .zero 中间态）/ `relayout()`（仅触发）。`intrinsicContentSize` 默认返回 `cachedSize`（子类 override 成 noIntrinsicMetric + cachedSize）。覆盖两种形态——无给定轴（内容自算、一次稳定，如 Button）/ 依赖给定轴（换行、靠收敛求稳，如 Flow）。`SelfSizingFlowView` 已迁入。
- **两个正交维度**：维度一「宽度策略」决定每行放几个——1) `self.width + columnsPerRow` 反推 itemSize（均分）；2) item self-sizing 反推换行（流式）。二者互斥。维度二「高度策略」决定行高——固定 `itemHeight` vs 逐行 self-sizing。
- **家族按维度一切，不按实现/高度切**：`SelfSizingGridView`（均分）/ `SelfSizingFlowView`（流式）/ `SelfSizingWaterfallView`（瀑布流，未来）。collectionView 与否只是实现细节，落在维度之下。
- **依赖顺序**：变高必须建立在「每行成员已确定」之上——先维度一（换行）后维度二（行高 = 该行 max(item 高)）；变高不是平行新家族，而是每个家族的内部演进。
- **变高终结公式法**：总高从「行数 × itemHeight」退化为「Σ 每行 max(item 高)」，且每行 max 依赖实测每个 item → 退回 `systemLayoutSizeFitting` / contentSize KVO，`SelfSizing` 系列「公式法、不碰 KVO」的立身之本失效。
- **硬边界：self.height 与 cell 复用互斥**：要拿完整总高必须全展开 + 关自身滚动 → collectionView 全量 materialize、不触发重用；离屏（被祖先推出屏幕）≠ 回收（回收只看自身 contentOffset + bounds）。小 N 用 self-sizing，大 N 用自滚动，二者是不同 view。
- **API 方向：裸数组为真身，`dataSource` 共存（`dataSource != nil` 判定），无复用/无 deq。** 先期用裸 `update(items: [UIView])` 简化；后续补 `dataSource` protocol（仅 `numberOfItems` + `itemAt`，无 `sizeForItemAt`、无 delegate），价值是「UI 与数据源分离、item 构造下沉到 model」，`reloadData()` 内 for 循环拉快照收敛回裸数组，布局引擎零 fork。离屏回收复用 ⟂ 全展开，故不提供 `dequeue`；「同 index 实例复用」职责下沉业务——model 在 `itemAt` 里自持 `[index: UIView]` 缓存（框架不缓存、不 diff、不 configure，因框架级复用需 key/命中/失效追踪，等价 diff）。调用次数确定性：`itemAt` 只在 `reloadData` 调、每 index 恰好一次，布局收敛（relayout/layoutSubviews/intrinsic 查询）绝不重调。事件无 delegate——item 非 cell，加手势易冲突，点击由 item 在 `itemAt` 内自处理。父类只规定 item 的「布局思路」（Grid=适应 frame / Flow=自报尺寸），不规定测量实现（`sizeThatFits` 手算 vs `systemLayoutSizeFitting` 约束求解由 item 自定）；不引入 `configure` / 业务手填宽度。CSS flexbox 概念（flex-basis/grow/shrink/wrap/justify）与原生 `UICollectionViewFlowLayout`+delegate 尺寸之间的取舍，仍在维度一内部待定。
- **config 边界（参数 vs 不变量）**：config 只承载「同算法换输入」的参数（`columnsPerRow` 值、gap、itemHeight），不承载「算法翻转」的不变量（谁算尺寸、怎么换行、总高怎么求、滚不滚）。可操作判据：删掉某字段 view 能否仍完整工作——能则参数，不能则是不变量、该新对象。红色信号：config 出现 `mode`/`isSelfSizing` 枚举、或某字段只在某分支下有意义（dead field）。Grid 内部演进：均分 → 比例列宽（`columnWeights: [CGFloat]?`，nil=均分、非 nil=按权重）仍是不变量内参数（都是「容器把总宽按系数分给每列、永远填满」）；到「定宽/弹性列」引入绝对宽 → 跳出「永远填满」，不变量翻转，归 Flow（`sizeForItemAt` 自报宽，天然容纳「定宽 + 内容宽」混合）或表格框架（列宽规格），非 Grid 内配置。
- **Grid/Flow 接口镜像**：同一原生方法 `sizeForItemAt` 在 Grid 是「禁」（容器独占尺寸、config 有 `columnsPerRow`），在 Flow 是「必」（item 自报尺寸、config 无 `columnsPerRow`）——用「禁/必」把宽度决策权移交写进 API 语义，学习成本趋近于零。
- **CSS flex 概念映射**：比例列宽 ≈ `flex-grow`（`flex:1` 里的 grow，均分 = 权重全 1），只取 grow「分正空间/剩余」这一半，不取 shrink「分负空间/压缩」——因为 Grid 永远填满、永无负空间；一旦要 shrink（列宽和 > 容器宽）即跳出「永远填满」，归 Flow/表格。Grid 职责收敛为「容器把一行相对填满，只管 grow」。
- **主轴 / 副轴 / 方向（不变量级，待议）**：Grid/Flow 之上存在更通用的 flex 概念——主轴（排布方向）、副轴（换行增长方向）、方向（row/column）。当前 SelfSizing 默认 row：主轴水平、副轴垂直、`self` 撑开副轴（高度）。方向翻转为 column（垂直排、水平换列）时，「self 撑开哪根轴」随之翻转（row 撑高 / column 撑宽），属不变量级而非 config 参数（塞 `direction` 就是 mode 枚举红色信号）。CSS flexbox 无「self 尺寸」概念，故「撑开轴翻转」是 SelfSizing 特有复杂度。建议：先把 row 这条线做透（变宽/变高/最后一行），摸清「主轴/副轴」在实现里的真实落点，再决定方向是独立维度还是另起 `SelfSizingColumnView`。
- **最后一行布局（空间富余的平移，参数级）**：最后一行不满 `columnsPerRow` 时，与课题 5「header 空间富余」同构（一行 item 富余怎么分）。策略：1) 保持格子（现状，左对齐、列对齐）；2) 保持格子宽 + 整体居左/中/右（justify）；3) 均分总宽（stretch，item 变宽铺满）。策略 3 使最后一行 item 比前面宽、列线错位——徽章墙要、统计卡是灾难，须可选不可默认。实现捷径：最后一行可视作「columnsPerRow=剩余个数的临时 Grid」，`itemSize` 分母换成剩余个数，不碰布局引擎与不变量。

### 7. SpreadSheet 表格框架提取（Venue）
- 来源：`XiaoMai/b/XMBusiness/Business/TaiChi/Venue` 的仿 excel 表格。
- **已拆成两层，独立课题**：
  - **7A 第一层——可复用 scroll + cell**（已落地）：`DTB.ReusableScrollView` + `DTB.ReusableCell` + `ReusableScrollViewDataSource`，见 `Sources/UIKit/Classes/View/Scroll/ReusableScrollView.swift`；demo 在 `Sample/Gallery/Scroll/`（`SGScrollViewController` + `ScrollDemoCell`，已挂画廊「Scroll」页）。研究与选型结论见 `Docs/SpreadSheet-Scroll-Layer1-Research.md`。
  - **7B 第二层——与业务分离的网格布局框架**：`SS.VenueLayoutEngine`（topo 布局），先不动。
- **核心结构**：三块同步 scrollView——左侧行表头 `leftScrollView` + 顶部列表头 `topScrollView` + 网格 `gridScrollView`，`scrollViewDidScroll` 三向联动；捏合缩放（`setScale` + 锚点 `calOffset`）。
- **布局引擎（7B）**：`SS.VenueLayoutEngine`（measure-solve-layout）——`TopoHeader`（树形/多级合并表头，children）+ `TopoGrid`（逻辑行列 + colSpan/rowSpan 占位）纯算 frame + contentSize，与 view 解耦。
- **复用机制（7A）**：`XMScrollView`（UIScrollView 子类）+ `XMScrollViewModel` + `XMReusableViewManage`（`Set<UIView>` 池）+ `XMScrollViewDataSourceManage`（可见求交），非 UICollectionView。
- **7A 能力/边界**：model 携带 `frame`+`identifier`+强引用 `view`，frame 由外部布局算好塞入；滚动回收靠消费方 `scrollViewDidScroll` 手动 `reloadLocationData()`；无 indexPath/section、无 `prepareForReuse`；联动/缩放消费方自己做。
- **7A 已发现问题（迁移必处理）**：retain cycle（`model.view` ↔ cell.model 互持，`configAllViews` 不置 nil → 换 dataSource 泄漏）；复用池 `isKind(of:)` 线性扫 O(n)、identifier 语义弱；无 `prepareForReuse`；首次 dataSource 赋值渲染为空靠 reload 兜底；model 混入 view 字段耦合数据/布局/视图。
- **7A 业内方案（已研究）**：`SpreadsheetView`（MIT/3.5k stars，UIScrollView+自建 ReuseQueue，同架构；其 `ReuseQueue`=类型化 Set 池 `dequeueOrCreate`、可见 cell=`ReusableCollection` 地址字典+`columnRecords`/`rowRecords` 二分、`LayoutEngine` 独立，可对标）vs `SwiftSpreadsheet`（UICollectionViewLayout，弱/停更）。**无独立 drop-in 的「可复用 scroll+cell」框架**：该 primitive 成熟形态只有 UICollectionView / SpreadsheetView 滚动层 / Texture（Texture 不做复用）。选型待用户拍板（A 迁移优化 XMScrollView / B UICollectionView+layout / D fork 现代化 SpreadsheetView 抽取滚动层）。详见 `Docs/SpreadSheet-Scroll-Layer1-Research.md`。
- **7A 落地决策（最终版）**：**身份 = index**（类比 indexPath），**无 item 对象**；数据源协议三方法 `numberOfItems` / `frameForItemAt(index)` / `cellForItemAt(index)`（frame 由业务算、属第二层布局）；容器只干一件事——内部 `frameForItemAt ∩ viewport` 纯数学判断 → 离屏回收、入屏渲染。**容器自驱（不劫持 delegate）**：offset（KVO `contentOffset`）、contentSize（KVO `contentSize`）、bounds（`layoutSubviews` 尺寸去重）三源自动走**增量** reconcile；`delegate` 原样留给外层（3 联动只改 offset 不管重用）。**数据变化**：index 作 key 感知不到内容变，业务换数据后显式调 `reloadData()` 做全量回收+重渲染（= UITableView `reloadData`）。`dequeueReusableCell(as:)` 按 cell 类型分桶（`ObjectIdentifier` 键，无 `register`/`cls.init`/`required init`，miss 由业务 `?? MyCell()` 创建）；cell 由 `visibleCells`（index→cell 字典）持有。**否决了**：item 对象（`ReusableScrollViewItem`）+ `ObjectIdentifier` 作 item key + IndexPath 二维 + 外部 `visibleItems` 传参。
- **7A v2：frame 缓存 + 继承 zoom**（2026-09-17）：`ReusableScrollView` 改为**继承 `DTB.ZoomScrollView`**（pinch + 中心点补偿由父类给），并加 **frame 缓存**——`frameForItemAt` 只在缓存失效时（首帧 / `reloadData()` / `invalidateFrameCache()`）按 index 全量拉一次，之后**含滑动每一帧**只做「缓存 frame ∩ 视口」纯数学比较（不再协议派发、不再让业务重算 frame）；`contentSize` 改由缓存 frame **包围盒推导**，业务不必再手设。cell 的唯一父视图改为内部 `contentView`（也是 transform 的作用对象）。**两套缩放机制共用一套可见集判断**：视口 `÷ scale` 换算回基准坐标系再与缓存求交（`A∩B≠∅ ⟺ A/s∩B/s≠∅`），只在「怎么摆」分叉——`.transform` 保持基准 frame 交给 `contentView.transform`（位图、文字模糊），`.frame` 逐格摆到 `base × scale`（矢量、cell 变大 → label 重折行、文字变多）。`ZoomScrollView` 相应新增两个 override 口子 `zoomTargetView()` / `zoomDidChangeScale(_:)`。demo 在 `Sample/Gallery/Zoom/`（同款网格各挂一套机制 + `ZoomDemoCell` 长文字格子，各自展示 reconcile 开销）。**新增文件进 dev pod 后必须 `pod install --no-repo-update`**。
- **7A 性能诊断**：容器只对外暴露 `reconcileVisible` 的开销（`lastReconcileCost`/`averageReconcileCost`/`reconcileCount`/`resetPerf()`），**不放 print**（print 在热路径上会污染被测分布）。注意该数=方法调用耗时，**含** frame 代理全量与重用全流程，但**不含** cell 的 `layoutSubviews`/绘制（延迟到 CA commit）；label 重排属绘制帧耗时，二者不可混进同一张表。

### 8. Cell 动态高度（template cell 路线，独立课题）
- 与 SelfSizingFlowView 无关：FlowView 是「流式换行容器」（算 size），Cell 动态高度是「消费侧怎么把 size 变成 cell 高度」。
- 深度研究结论（留档 `Docs/SelfSizingFlowCell-Research.md`）：wrap-dependent（高依赖宽）的自尺寸 cell，`automaticDimension + autolayout` 天然失败——测量时宽未定。
- 五类方案：1) 参数化宽度（preferredMaxLayoutWidth 模式，layoutSubviews 重置宽）2) 离屏 template cell + heightForRowAt 缓存（测前 pin 宽）3) 手写 sizeThatFits + layoutSubviews 4) override systemLayoutSizeFitting（cell 层强制二遍）5) UICollectionViewFlowLayout + estimatedItemSize = automaticSize。
- frame 路线（2、3）对 wrap-dependent 最 robust；稍后再展开实现。

### 9. 缩放手势 + scale 计算封装（独立功能，衍生自课题 7）
- **独立性**：scale/zoom **独立于 `ReusableScrollView`**，是单独的重要功能，可单独做、单独验证。
- **落地类**：`DTB.ZoomScrollView`（`Classes/View/Scroll/ZoomScrollView.swift`，未来 `ReusableScrollView` 父类）+ `DTB.ZoomAnchorCompensation.centerOffset`（纯数学中心点补偿）。
- **API（已定）**：`scale` 替代 `zoomScale`；自定义 pinch + 中心点补偿；静态参数收拢进 `ZoomConfig`（`mechanism`/`minimumScale`/`maximumScale`）+ `update(config:)` 一次刷入；`ZoomScrollViewDelegate`（`viewForZooming(in:)` / `zoomScrollViewDidChangeScale(_:)`）仿原生 `UIScrollViewDelegate`，挂独立 `zoomDelegate`（不劫持 `delegate`）；**只保留 center 锚点**（删 `ZoomAnchor.finger`）。
- **两个 override 口子（供子类接管）**：`open func zoomTargetView() -> UIView?`（`transform` 的作用对象，默认问代理）、`open func zoomDidChangeScale(_:)`（`frame` 的重排入口，默认转交代理）。`ReusableScrollView` 即靠这两个口子自管缩放（返回 `contentView` / 转交后自 reconcile），**已落地**。
- **两类指标不可混（重要）**：**方法调用耗时**（如 `reconcileVisible`，函数起止可测，含同步触发的全部工作）≠ **绘制帧耗时**（延迟到 CA commit 的 layout/draw/合成，归因不到函数）。`addSubview` / `cell.frame = x` / `view.frame = x` 之后引发的工作都**不在**方法耗时内。结论：帧指标下结论（会不会卡），方法指标做归因（为什么）。
- **现状**：XM 缩放 = 自定义 pinch 手势 + 中心点数学（保持视觉中心不变）；scrollview 自带 zoom 手势无此能力。
- **待完成**：缩放手势冲突避免（与 scrollView 自带手势，生产级）。
- **与 7A 解耦**：7A 的 frame 计算优化（缓存 / 排序索引）**不引入 scale**；scale 作为独立功能单独做，二者正交。
- **关联**：scale 是「纯滑动/布局变化/缩放」三态里「缩放态」的独立处理入口；7A 缓存只解决纯滑动态，缩放态由本功能负责。
