# Basic — Foundation / UIKit 扩展

## 概述

`DTBKit/Basic` 依赖 `Core`，提供 Foundation / UIKit 类型的 `.dtb` 扩展、远程图片 Provider、窗口 / 场景 Provider，以及 `DTB.config`。数值 / 时间 / 几何转换见 [[basic-types]]，格式化 / 缓存 / 高保真见 [[basic-utilities]]。

## Foundation 类型扩展

### String

```swift
// 计数与判空
"abc".dtb.count()                 // → Int
"abc".dtb.last()                  // → DTB.Wrapper<String>?
" ".dtb.isEmpty()                 // → Bool
" ".dtb.isBlank()                 // → Bool（trim 后为空）
"  a  ".dtb.noBlank()             // → DTB.Wrapper<String>（去除首尾空白）

// 内容判断
"123".dtb.isPureInt()             // → Bool
"abc".dtb.allSatisfy(chars: .alphanumerics)
"abc".dtb.has(nsRange: range)     // → Bool
"abc".dtb.range(of: "b")          // → NSRange?

// 正则
"abc".dtb.isMatches("^a")         // → Bool
"13800000000".dtb.isRegular(.init("^\\d{11}$"))

// URL 参数
"/path".dtb.urlAppendParams(["a": "1"]).value
"/path?a=1".dtb.urlParams()       // → [String: String]

// 编码
"abc".dtb.toData()                // Data?
"abc".dtb.data().value            // DTB.Wrapper<Data>?
```

### JSON

```swift
// Collection → JSON String
dict.dtb.jsonString()?.value

// String / Data → 模型
let model: MyModel? = jsonString.dtb.json()
let dict = jsonString.dtb.jsonDict()      // [String: Any]?
let array = jsonData.dtb.jsonArray()      // [Any]?

// Collection → 模型
let model: MyModel? = dict.dtb.json()
```

### NSMutableAttributedString / AttributedStyle

```swift
let style = DTB.AttributedStyle(
    font: .systemFont(ofSize: 13),
    foregroundColor: .black,
    kern: 1.0
)

let attr = "".dtb.attr
    .append("text", style)
    .value

">>>".dtb.attr
    .setSub(">>", style: style)
    .addSub(">>", style: style)
    .value

attr.dtb.string()      // DTB.Wrapper<String>
attr.dtb.mString()     // DTB.Wrapper<NSMutableString>

style.attr             // [NSAttributedString.Key: Any]
```

`DTB.AttributedStyle` 支持 `font` / `paragraphStyle` / `foregroundColor` / `backgroundColor` / `strokeColor` / `underlineColor` / `strikethroughColor` / `kern` / `tracking` / `baselineOffset` / `obliqueness` / `strokeWidth` / `ligature` / `underlineStyle` / `strikethroughStyle` / `expansion` / `shadow` / `textEffect` / `attachment` / `link`，另有 `init(attr:)` 从字典反向构造。

### UserDefaults

```swift
UserDefaults.dtb.clear(key)
UserDefaults.dtb.isVaild(key)          // → Bool
UserDefaults.dtb.read(key)             // → Value?
UserDefaults.dtb.write(value, key: key)

UserDefaults.dtb.read(codable: key)    // Codable
UserDefaults.dtb.write(codable: model, key: key)
```

### Bundle

```swift
Bundle.dtb.allBundleUrls()             // → [URL]（.app 与 Frameworks 下的 *.bundle）
Bundle.dtb(SomeClass.self)             // → Bundle?
Bundle.dtb(bundleURL)                  // → Bundle?
Bundle.dtb("DTBKitSportTheme")         // → Bundle?（按名称搜索）
```

### NSError

```swift
NSError.dtb("网络错误")                 // → NSError，code -1
NSError.dtb("网络错误", code: 404)      // → NSError
NSError.dtb(nil)                        // → NSError（" is nil"）
NSError.dtb.ignore()                    // → NSError（空描述，code 0）
```

### NSRange

`NSRange` 只实现了 Core 的 `OptionalCheckable`：

```swift
let range: NSRange? = nil
range.dtb_or()                  // → NSRange，默认值为 .init(location: 0, length: 0)
range.dtb_isInvalid()           // → Bool
```

## UIKit 类型扩展

### UIImage

```swift
image.dtb.ci()                  // → DTB.Wrapper<CIImage>?
image.dtb.scale(to: 0.5)        // → DTB.Wrapper<UIImage>?
UIImage.dtb.remote(url)         // 异步加载远程图片（依赖 remoteImageKey）
```

### UIImageView / UIButton

```swift
imageView.dtb.hiddenWithEmptyImage()
imageView.dtb.setImage(with: url, placeholder: placeholder)
button.dtb.setImage(with: url, placeholder: placeholder)
```

`setImage(with:placeholder:completedHandler:)` 走 `imageViewSetImageKey` / `buttonSetImageKey`，由 Kingfisher 或 SDWebImage 模块提供实现。

### UILabel

```swift
label.dtb.hiddenWithEmptyText()
```

### UITableView

```swift
let tableView = UITableView.dtb.plain(self, cells: [MyCell.self])
let grouped = UITableView.dtb.grouped(self, cells: [MyCell.self], headerFooters: [MyHeader.self])

tableView.dtb.registerCell(MyCell.self)
tableView.dtb.registerHeaderFooterView(MyHeader.self)

let cell: MyCell = tableView.dtb.dequeueReusableCell(indexPath) ?? MyCell()
let cell2: MyCell = tableView.dtb.dequeueReusableCellEnsured(indexPath)
```

### UICollectionView

```swift
collectionView.dtb.registerCell(MyCell.self)
collectionView.dtb.registerHeader(MyHeader.self)
collectionView.dtb.registerFooter(MyFooter.self)

let cell: MyCell = collectionView.dtb.dequeueReusableCellEnsured(for: indexPath)
let header: MyHeader = collectionView.dtb.dequeueReusableSupplementaryViewHeaderEnsured(for: indexPath)
```

### UIViewController

```swift
UIViewController.dtb.topMost()          // → UIViewController?（静态）
UIViewController.dtb.popAnyway()        // → Bool

vc.dtb.topMost()?.value                 // → DTB.Wrapper<UIViewController>?
vc.dtb.previous()?.value                // → DTB.Wrapper<UIViewController>?
vc.dtb.popAnyway()                      // → Bool
vc.dtb.popToMainRootAnyway()            // → Bool
```

## 窗口 / 场景 Provider

```swift
UIWindow.dtb.keyWindow()                // → UIWindow?
UIWindowScene.dtb.keyWindowScene()      // → UIWindowScene?
```

需要先注册：

```swift
DTB.Providers.register(DTB.DefaultWindowProvider(window), key: DTB.Providers.windowKey)
DTB.Providers.register(DTB.DefaultSceneProvider(), key: DTB.Providers.sceneKey)
```

## AppManager 扩展

```swift
DTB.app.isDebug()        // → Bool
DTB.app.displayName      // → String
DTB.app.version          // → String (CFBundleShortVersionString)
DTB.app.build            // → String (CFBundleVersion)
```

## 关联

- [[basic-types]] · [[basic-utilities]] · [[third-party]]
- [[../concepts/provider]] — 图片 / 窗口 / 场景 Provider
