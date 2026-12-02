# UIKit — 基础组件与视图

## 概述

`DTBKit/UIKit` 依赖 `Basic` + `Theme` + `SportTheme` + SnapKit + Toast + MJRefresh。提供基础类、视图组件、布局工具、文件浏览器、滚动 / 缩放、自尺寸布局与 Segment。Alert / HUD / Toast / 导航 / WebView 见 [[uikit-system]]。

## 基础类

### BaseView / BaseControl

```swift
open class BaseView: UIView, DTB.LayoutEventLazyFireable
open class BaseControl: UIControl
```

`BaseControl` 遵循 `ControlStateConfigable`，子类可以按 `UIControl.State` 存一套配置。

### BaseViewController

```swift
open class BaseViewController: UIViewController, SimpleNavigationBarHandler
```

提供 `setupNavigatonBar(with:)`（见 [[uikit-system]]）。

### LayoutEventLazyFireable

```swift
public protocol LayoutEventLazyFireable: UIView
public enum LayoutEventLazyFireTiming: String, CaseIterable
```

把「首次布局完成」延后到真正需要时再触发，避免 `.zero` 中间态。

## 视图组件

### DTB.Button

```swift
DTB.Button()
```

按状态配置（默认 `.normal`）：

```swift
button.setConfig(buttonStyle, for: .normal)
button.setShape(shapeStyle, for: .normal)
button.setGradient(gradientStyle, for: .normal)
button.setBackgroundColor(.red, for: .normal)
button.setTitle("标题", for: .normal)
button.setTextColor(.white, for: .normal)
button.setFont(.systemFont(ofSize: 15), for: .normal)
button.setAttributedText(attr, for: .normal)
button.setImage(image, for: .normal)
button.setTintColor(.red, for: .normal)
button.setContentEdgeInsets(.init(top: 8, left: 16, bottom: 8, right: 16), for: .normal)
button.setImageSize(CGSize(width: 16, height: 16), for: .normal)
button.setImageDirection(.right, for: .normal)
button.setImageOffset(CGVector(dx: 4, dy: 0), for: .normal)
```

### DTB.Container / ContainerView

```swift
let box = DTB.Container(child: label, style: containerStyle)
let plain = DTB.ContainerView()
plain.updateUI(containerStyle)
```

`Container<C>` 按 `ContainerStyle` 的 `margin` / `padding` 包裹子视图。

### DTB.Label / EdgeLabel

```swift
let label = DTB.Label()          // BaseSelfSizingView 子类
label.updateUI(labelStyle)
label.text = "hello"
label.attributedText = attr
label.label { $0.textAlignment = .center }

let edge = DTB.EdgeLabel()
edge.edgeInsets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
```

### ShapeView / GradientView

```swift
shapeView.updateUI(shapeStyle)
gradientView.updateUI(gradientStyle)
```

### LinkTextView

```swift
let textView = DTB.LinkTextView()
textView
    .addLink("dtb.policy.ts")
    .addLink("dtb.policy.pp", value: "pp://")
    .textAttr(attr)
    .linkAttr(linkAttr)
    .linkConfigsFinished()
    .tapDelegate(self)
```

```swift
public protocol LinkTextViewDelegate: AnyObject {
    func linkTextView(_ view: DTB.LinkTextView, shouldInteract linkKey: String)
}
```

### VoidView / VoidLayer

空白占位视图 / 图层，配合 `LayoutManager.spacer()`、`sizedBox` 使用。

### Crumbs 系列

`Crumb1` / `Crumb3` 是内部行模板（`internal`），不对外暴露；`FileBrowser` 的行视图参照它实现。

## 布局工具

```swift
DTB.layout.setPriorityLow(view, .horizontal)
DTB.layout.setPriorityHigh(view, .vertical)
DTB.layout.setPriority(view, .defaultHigh, .horizontal)

let spacer = DTB.layout.spacer()
let box = DTB.layout.sizedBox(width: 8)
```

## TableView 组件

```swift
open class BaseTableViewCell: UITableViewCell
open class ContainerTableViewCell: BaseTableViewCell
```

## 文件浏览器（FileBrowser）

### 节点契约

```swift
public protocol PathNode {
    var nodeName: String? { get }
}

public protocol FileNode: PathNode {
    var nodeKind: DTB.FileNodeKind { get }
    var nodeSize: Int64? { get }
    var nodeIconToken: String? { get }
}

public enum FileNodeKind: Equatable {
    case folder
    case file
}
```

框架只读 `nodeName` 用于展示；身份（id / url）由业务自己的 model 携带——路径项和内容节点都直接传业务 model，框架取内容时会把同一个值原样回传，业务 `as?` 收窄即可。`nodeSize` / `nodeIconToken` 默认实现返回 `nil`。

### FilePathStack

```swift
var stack = DTB.FilePathStack(rootID: "root")
stack.depth
stack.rootID
stack.topID
stack.index(of: "id")
```

纯值类型，只记录 id 序列；推栈 / 出栈由业务自己做。

### PathBarView

```swift
public protocol PathBarViewDataSource: AnyObject {
    func pathBarItemNumbers(_ bar: DTB.PathBarView) -> Int
    func pathBar(_ bar: DTB.PathBarView, itemFor index: Int) -> any DTB.PathNode
}

public protocol PathBarViewDelegate: AnyObject {
    func pathBar(_ bar: DTB.PathBarView, canSelectAt index: Int) -> Bool
    func pathBar(_ bar: DTB.PathBarView, didSelectAt index: Int)
}

pathBar.dataSource = self
pathBar.delegate = self
pathBar.reloadData()
```

从左到右排列，两端渐隐提示可滚动，当前层自动滚到可见区域。

### FileListView

```swift
public protocol FileListViewDelegate: AnyObject {
    func fileListView(_ list: DTB.FileListView, didSelectAt index: Int)
}

listView.delegate = self
listView.update(nodes)    // [any DTB.FileNode]
```

哑组件：给什么画什么，只上报行号。

### FileBrowserView

```swift
public protocol FileBrowserPathDataSource: AnyObject {
    func fileBrowserPathNumbers(_ browser: DTB.FileBrowserView) -> Int
    func fileBrowser(_ browser: DTB.FileBrowserView, pathItemFor index: Int) -> any DTB.PathNode
}

public protocol FileBrowserNodeDataSource: AnyObject {
    func fileBrowser(
        _ browser: DTB.FileBrowserView,
        nodesOf node: any DTB.PathNode,
        completion: @escaping (Result<[any DTB.FileNode], Error>) -> Void
    )
}

public protocol FileBrowserDelegate: AnyObject {
    func fileBrowser(_ browser: DTB.FileBrowserView, canSelectPathAt index: Int) -> Bool
    func fileBrowser(_ browser: DTB.FileBrowserView, didSelectPathAt index: Int)
    func fileBrowser(_ browser: DTB.FileBrowserView, canSelectNodeAt index: Int) -> Bool
    func fileBrowser(_ browser: DTB.FileBrowserView, didSelectNodeAt index: Int)
}

browser.pathDataSource = self
browser.nodeDataSource = self
browser.delegate = self
browser.reloadData()
```

- 路径同步、内容异步：路径源答「现在有哪几层」，内容源答「末端节点这一层有什么」
- 内容回调**必须回主线程**；`.success([])` 表示这一层确实没有内容
- 过期回调由业务侧处理（框架不认请求序号）
- `canSelectPathAt` / `canSelectNodeAt` 返回 `false` 时整次点击作废

## 滚动与缩放

### ZoomScrollView

```swift
open class ZoomScrollView: UIScrollView

public struct ZoomConfig {
    public var mechanism: ZoomMechanism = .frame
    public var minimumScale: CGFloat = 0.5
    public var maximumScale: CGFloat = 3.0
}

public enum ZoomMechanism { case transform, frame }

public protocol ZoomScrollViewDelegate: AnyObject {
    func viewForZooming(in zoomScrollView: DTB.ZoomScrollView) -> UIView?
    func zoomScrollViewDidChangeScale(_ zoomScrollView: DTB.ZoomScrollView)
}
```

```swift
scrollView.scale                       // 只读，替代 zoomScale
scrollView.update(config: config)
scrollView.setScale(2.0)               // 程序化缩放，带中心点补偿
scrollView.zoomTargetView()            // 子类可重写
scrollView.zoomDidChangeScale(2.0)     // 子类可重写
```

自定义 pinch，禁用原生 zoom；`.transform` 只做位图缩放，`.frame` 会重排 frame。

### ReusableScrollView / ReusableCell

```swift
public protocol ReusableScrollViewDataSource: AnyObject {
    func numberOfItems(in scrollView: DTB.ReusableScrollView) -> Int
    func reusableScrollView(_ scrollView: DTB.ReusableScrollView, frameForItemAt index: Int) -> CGRect
    func reusableScrollView(_ scrollView: DTB.ReusableScrollView, cellForItemAt index: Int) -> UIView?
}

scrollView.reloadData()
scrollView.invalidateFrameCache()
let cell = scrollView.dequeueReusableCell(as: MyCell.self) ?? MyCell()
```

自驱式离屏回收：frame 全量拉取一次并缓存，之后只做「缓存 frame ∩ 视口」的纯数学比较；`delegate` 留给外层。性能指标：`visibleCellCount` / `cachedFrameCount` / `averageReconcileCost` / `resetPerf()`。

## 自尺寸布局

### BaseSelfSizingView

```swift
open class BaseSelfSizingView: UIView {
    open func layoutInferSize(by size: CGSize) -> CGSize
}
```

子类在 `layoutInferSize(by:)` 里布局并返回推断尺寸，基类负责缓存与 `invalidateIntrinsicContentSize`。

### SelfSizingGridView

```swift
public struct SelfSizingGridConfig {
    public var itemWidth: CGFloat?
    public var itemHeight: CGFloat?
    public var itemsPerLine: Int
    public var lineSpacing: CGFloat
    public var itemSpacing: CGFloat
}

public protocol SelfSizingGridDataSource: AnyObject {
    func numberOfItems(in gridView: DTB.SelfSizingGridView) -> Int
    func gridView(_ gridView: DTB.SelfSizingGridView, itemAt index: Int) -> UIView
}

grid.update(items: views)
grid.update(config: config)
grid.reloadData()
```

均分列宽；`itemHeight` 固定 → 横排，`itemWidth` 固定 → 竖排，双固定 → 换行。

### SelfSizingFlowView

```swift
public struct SelfSizingFlowConfig {
    public var axis: DTB.Axis = .horizontal
    public var alignment: DTB.Alignment
    public var lineSpacing: CGFloat
    public var itemSpacing: CGFloat
}

public protocol SelfSizingFlowViewDataSource: AnyObject {
    func numberOfItems(in flowView: DTB.SelfSizingFlowView) -> Int
    func flowView(_ flowView: DTB.SelfSizingFlowView, itemAt index: Int) -> UIView
}

flow.update(items: views)
flow.update(config: config)
flow.reloadData()
```

item 自报尺寸，逐排排列、超界换排。

## Segment

### SegmentItem

```swift
open class DTB.SegmentItem: UIView {
    open var isSelected: Bool
    open func reloadAppearance()
}
```

`DefaultSegmentItem` / `DefaultSegmentHeader` 是默认实现。

### SegmentHeaderView

```swift
public protocol SegmentHeaderViewDataSource: AnyObject {
    func segmentHeaderItemNumbers(_ header: DTB.SegmentHeaderView) -> Int
    func segmentHeader(_ header: DTB.SegmentHeaderView, itemFor index: Int) -> DTB.SegmentItem
}

public protocol SegmentHeaderViewDelegate: AnyObject {
    func segmentHeader(_ view: DTB.SegmentHeaderView, canSelectAt index: Int) -> Bool
    func segmentHeader(_ view: DTB.SegmentHeaderView, didSelectAt index: Int)
}

header.setSelectedIndex(1)
header.reloadData()
```

### SegmentView

```swift
public protocol SegmentViewDataSource: AnyObject {
    func segmentItemNumbers(_ view: DTB.SegmentView) -> Int
    func segmentHeader(_ view: DTB.SegmentView) -> DTB.SegmentHeaderView
    func segment(_ view: DTB.SegmentView, itemFor index: Int) -> DTB.SegmentItem
    func segment(_ view: DTB.SegmentView, pageFor index: Int) -> UIView
}

public protocol SegmentViewDelegate: AnyObject {
    func segment(_ view: DTB.SegmentView, canSelectPageAt index: Int) -> Bool
    func segment(_ view: DTB.SegmentView, willHidePageAt index: Int)
    func segment(_ view: DTB.SegmentView, willShowPageAt index: Int)
    func segment(_ view: DTB.SegmentView, didSelectPageAt index: Int)
}

segmentView.pageView(at: 0)
segmentView.setSelectedIndex(1)
segmentView.reloadData()
```

### SegmentCandy

`SegmentCandy` 把 `SegmentViewDataSource` / `SegmentViewDelegate` 的样板收敛成一个协议：

```swift
final class MyVC: DTB.BaseViewController, DTB.SegmentCandy {
    var segment: DTB.SegmentView { ... }
    var childPages: [UIViewController] { [page0, page1] }
    var movedIndexes: Set<Int> = []

    func segmentHeader(_ view: DTB.SegmentView) -> DTB.SegmentHeaderView { ... }
    func segment(_ view: DTB.SegmentView, itemFor index: Int) -> DTB.SegmentItem { ... }
}

reloadSegmentData()
```

协议扩展已经实现了 `segmentItemNumbers` / `pageFor` / `willHide` / `willShow` / `canSelect` / `didSelect`，业务只需提供 `segment`、`childPages`、`movedIndexes` 与标题项。

## 模型

```swift
DTB.CellModel
DTB.SectionModel
DTB.ImageData
DTB.TabBarModel
DTB.TabBarItemModel
```

## 关联

- [[uikit-system]] — Alert / HUD / Toast / 导航 / WebView
- [[theme-styles]] — 样式模型
