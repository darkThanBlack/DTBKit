# Basic — 格式化 / 缓存 / 可选值 / 高保真

## 全局配置（DTB.config）

`DTB.ConfigManager` 存放「有且只有一种」的默认值，单次写入、多次读取。

```swift
DTB.config.designBaseSize     // CGSize，默认 375 x 667
DTB.config.decimalBehavior    // NSDecimalNumberHandler，默认 plain / scale 15
DTB.config.timeZone           // 默认 Asia/Shanghai
DTB.config.locale             // 默认 zh-CN
DTB.config.calendar           // 默认 gregorian
```

写入：

```swift
DTB.config.setDesignBaseSize(CGSize(width: 390, height: 844))
DTB.config.setDecimalBehavior(handler)
DTB.config.setTime(zone: .current, locale: .current, calendarIdentifier: .gregorian)
DTB.config.setCalendar(calendar)
```

## 格式化（Formatter）

### DateFormatterConfig — Date ↔ String

```swift
let config = DTB.DateFormatterConfig.date("yyyy-MM-dd HH:mm")
// 也可直接 DTB.DateFormatterConfig()，逐项设置
config.dateFormat = "yyyy/MM/dd"
config.locale = .current

config.string(from: date)     // → String?
config.date(from: "2026-12-02") // → Date?
```

`Date` / `String` 的收束入口：

```swift
date.dtb.toString()                                   // 默认 yyyy-MM-dd HH:mm
date.dtb.toString(config)                             // → String
date.dtb.string(formatter: config).value              // → DTB.Wrapper<String>

"2026-12-02".dtb.toDate(config)                       // → Date?
"2026-12-02".dtb.date(formatter: config)?.value       // → DTB.Wrapper<Date>?
```

字段覆盖 `DateFormatter` 的主要属性：`dateFormat` / `dateStyle` / `timeStyle` / `locale` / `timeZone` / `calendar` / `amSymbol` / `monthSymbols` 等。

### NumberFormatterConfig — Number ↔ String

```swift
DTB.NumberFormatterConfig.decimal(2, splitGroup: ",", prefix: "¥")
DTB.NumberFormatterConfig.maxDecimal(2, splitGroup: ",", suffix: "元")
DTB.NumberFormatterConfig.CNY()     // "¥1,234.56"
DTB.NumberFormatterConfig.RMB()     // "1,234.56元"

config.string(from: 1234.5)          // → String?
config.number(from: "1,234.5")       // → NSNumber?
```

链式设置：`decimal(_:)` / `maxDecimal(_:)` / `rounded(_:)` / `split(by:size:)` / `prefix(_:)` / `suffix(_:)`。

收束入口：

```swift
1234.5.dtb.toString(.CNY())                       // → String?
1234.5.dtb.string(formatter: config)?.value       // → DTB.Wrapper<String>?

"1,234.5".dtb.toNumber(.decimal())                // → NSNumber?
"1,234.5".dtb.number(formatter: config)?.value    // → DTB.Wrapper<NSNumber>?
```

## 缓存管理（DiskCache）

### CacheProvider 协议

```swift
public protocol CacheProvider {
    var primaryKey: String { get }
    func calculateDiskSize(_ completed: ((Result<Int64, Error>) -> ())?)
    func clearDisk(_ completed: ((Result<Void, Error>) -> ())?)
}
```

### DiskCacheManager

```swift
DTB.DiskCacheManager.shared.registerDiskProviders(providers)
DTB.DiskCacheManager.shared.unregisterDiskProviders(["key"])

DTB.DiskCacheManager.shared.formatFileSize(bytes)            // → String
DTB.DiskCacheManager.shared.querySize(url)                   // → Int64

DTB.DiskCacheManager.shared.calculatePhoneDiskInfo { info in }   // PhoneInfo?
DTB.DiskCacheManager.shared.calculateAppDiskUsage { bytes in }   // Int64
DTB.DiskCacheManager.shared.calculateDiskSizes(by: ["key"]) { dict in }
DTB.DiskCacheManager.shared.clearDisks(by: nil) { result in }
```

`PhoneInfo` 提供 `total` / `free` / `totalUsed`。

### 内置 Provider

```swift
DTB.FileCacheProvider.shared
DTB.URLCacheProvider()
DTB.WebViewCacheProvider()
DTB.KFCacheProvider()      // Kingfisher 模块
DTB.SDCacheProvider()      // SDWebImage 模块
```

## 可选值兜底（Optional 扩展）

见 [[core]]：

```swift
value.dtb_or(def) / dtb_isInvalid() / dtb_isValid()
count.dtb_isInvalidOrZero() / dtb_isPositive() / dtb_isNegative()
```

## 高保真适配（HighFidelity）

按设计稿尺寸等比缩放：

```swift
8.dtb.hf()                                  // 水平方向
8.dtb.hf(.scale(.vertical))                 // 垂直方向
8.dtb.hf(DTB.HFBehaviors { $0 * 2 })        // 自定义
```

基准来自 `DTB.config.designBaseSize`（默认 375 x 667），可在启动时替换。

缩放公式：

```
horizontal: value * screen.width  / base.width
vertical:   value * screen.height / base.height
```

## 正则表达式（DTB.Regulars）

`DTB.Regulars` 只提供「表达式容器」，不内置预设；需要时自行扩展：

```swift
extension DTB.Regulars {
    public static func phone() -> Self { .init("^\\d{11}$") }
}

"13800000000".dtb.isRegular(.init("^\\d{11}$"))
"abc123".dtb.isMatches("^[a-z]+\\d+$")
```

## 反射（ReflectManager）

```swift
ReflectManager.shared.mirror(object)    // → [String: Any]
```

## 关联

- [[core]] — Optional / Number 语义
- [[basic-types]] — 数值与时间
- [[theme]] — 主题资源
