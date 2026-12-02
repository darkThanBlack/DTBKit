# Basic — 数值 / 时间 / 几何 / 转换

## 数值类型

### 数值语义（NumberCheckable）

见 [[core]]。内置 `Int` / `Int8…Int64` / `Float` / `Double`。

### Double / Float / CGFloat（BinaryFloatingPoint）

```swift
let v: Double = 3.14159

v.dtb.doubleValue()          // → Double
v.dtb.int()                  // → DTB.Wrapper<Int>
v.dtb.int64()                // → DTB.Wrapper<Int64>
v.dtb.nsNumber()             // → DTB.Wrapper<NSNumber>
v.dtb.nsDecimal()            // → DTB.Wrapper<NSDecimalNumber>
v.dtb.string()               // → DTB.Wrapper<String>

v.dtb.sDate()                // 秒级时间戳 → DTB.Wrapper<Date>
v.dtb.msDate()               // 毫秒级时间戳 → DTB.Wrapper<Date>
v.dtb.sToMS()                // 秒 → 毫秒，DTB.Wrapper<Double>
v.dtb.msToS()                // 毫秒 → 秒，DTB.Wrapper<Double>

// 取整：返回 Double
v.dtb.round(to: 2)           // 四舍五入
v.dtb.floor(to: 2)           // 向下
v.dtb.ceil(to: 2)            // 向上
v.dtb.trunc(to: 2)           // 截断

// 取整：返回 DTB.Wrapper<Double>，可继续链式
v.dtb.rounded(to: 2).value
v.dtb.floored(to: 2).value

// 高保真缩放（见 basic-utilities）
v.dtb.hf()                   // → CGFloat
```

### Integer（FixedWidthInteger & SignedInteger）

```swift
let i: Int = 1764000000

i.dtb.intValue()             // → Int
i.dtb.int64Value()           // → Int64
i.dtb.double()               // → DTB.Wrapper<Double>
i.dtb.string()               // → DTB.Wrapper<String>
i.dtb.nsNumber()             // → DTB.Wrapper<NSNumber>
i.dtb.nsDecimal()            // → DTB.Wrapper<NSDecimalNumber>

i.dtb.sDate()                // 秒级时间戳 → DTB.Wrapper<Date>
i.dtb.msDate()               // 毫秒级时间戳 → DTB.Wrapper<Date>
i.dtb.sToMS()                // → DTB.Wrapper<Double>
i.dtb.msToS()                // → DTB.Wrapper<Double>

i.dtb.toDurationString(.text)    // "12小时33分"
i.dtb.minutesString()            // "02:30"
i.dtb.weekDayString(.iso)        // "周一"（默认 ISO 8601）
```

### NSDecimalNumber

```swift
// 构造（失败返回 notANumber）
NSDecimalNumber.dtb("123.45")       // 支持 String / Double / Int64 / NSDecimalNumber
NSDecimalNumber.dtb(123)

// 转换（notANumber 时返回 nil）
num.dtb.double()?.value             // DTB.Wrapper<Double>?
num.dtb.string()?.value             // DTB.Wrapper<String>?
num.dtb.doubleValue()               // Double?
num.dtb.stringValue()               // String?

// 精度运算，默认使用 DTB.config.decimalBehavior
num.dtb.plus(2.5)                   // +
num.dtb.minus(1.0)                  // -
num.dtb.multi(3.0)                  // *
num.dtb.div(2.0)                    // /（除数为 0 返回 notANumber）
num.dtb.power(2)                    // ^
num.dtb.multiPower10(3)             // * 10^

// 自定义 scale / rounding
num.dtb.plus(2.5, scale: 2, rounding: .plain)
```

## 时间

### Date 转换

```swift
date.dtb.s()                  // → DTB.Wrapper<Int64>（秒）
date.dtb.ms()                 // → DTB.Wrapper<Int64>（毫秒）
date.dtb.dayMinutes()         // → DTB.Wrapper<Int64>?（当天分钟数）
```

构造见 [[factory]]：`Date.dtb(s:)` / `Date.dtb(ms:)`。

### 日历运算（TimeCalendar+Basic）

```swift
date.dtb.minus(to: other, .day)          // → DTB.Wrapper<Int>?
date.dtb.isSame(to: other, [.year, .month])
date.dtb.isSameDay()                     // 默认与 Date() 比较
date.dtb.isSameMonth()
date.dtb.isSameYear()

date.dtb.dateComponents([.year, .month]) // → DateComponents
date.dtb.adding(by: components)          // → Self?
date.dtb.adding(1, unit: .day)           // → Self?
date.dtb.addingDay(1)
date.dtb.addingWeek(1)
date.dtb.addingMonth(1)
date.dtb.addingYear(1)

date.dtb.startOfYear() / startOfMonth() / startOfWeek() / startOfDay()
date.dtb.endOfYear()   / endOfMonth()   / endOfWeek()   / endOfDay()
```

日历来源是 `DTB.config.calendar`（默认 gregorian + Asia/Shanghai + zh-CN）。

### 相对时间（TimeRelative）

```swift
date.dtb.toRelativeString()
// 刚刚 / 3分钟前 / 今天 16:59 / 昨天 18:06 / 10-09 18:06

date.dtb.toRelativeString(barrier: [.today(), .yesterday()], baseDate: Date())
```

规则构造：

```swift
DTB.DateRelativeRule.defRules()
DTB.DateRelativeRule.negative()
DTB.DateRelativeRule.oneMinute()
DTB.DateRelativeRule.oneHour()
DTB.DateRelativeRule.today("HH:mm")
DTB.DateRelativeRule.yesterday("HH:mm")
DTB.DateRelativeRule.tomorrow("HH:mm")
DTB.DateRelativeRule.sameYear("MM-dd HH:mm")
DTB.DateRelativeRule.another("yyyy-MM-dd HH:mm")
```

### 时长（TimeDuration）

```swift
seconds.dtb.toDurationString(.text)      // "12小时33分"
seconds.dtb.toDurationString(.symbol)    // "12'33\""
seconds.dtb.minutesString()              // "02:30"
seconds.dtb.weekDayString(.iso)          // "周一"
seconds.dtb.weekDayString(.gregorian)    // "周日"
```

## 几何

### CGSize

```swift
size.dtb.safe()                  // 负值归零
size.dtb.isSquare()              // → Bool
size.dtb.center()                // → CGPoint
size.dtb.area()                  // → CGFloat
size.dtb.longer() / shorter()

size.dtb.inSquare()              // 取正方形（内切）
size.dtb.outSquare()             // 取正方形（外接）

size.dtb.margin(all: 8)          // 内缩
size.dtb.margin(dx: 8, dy: 4)
size.dtb.margin(only: insets)

size.dtb.padding(all: 8)         // 外扩
size.dtb.padding(dx: 8, dy: 4)
size.dtb.padding(only: insets)

size.dtb.aspectFit(to: target)   // 等比适应
size.dtb.aspectFill(to: target)  // 等比填充
```

### CGRect

```swift
rect.dtb.safe()
rect.dtb.margin(all: 8) / margin(dx:dy:) / margin(only:)
rect.dtb.padding(all: 8) / padding(dx:dy:) / padding(only:)
```

构造见 [[factory]]。

## 类型转换

### AnyConvert（DTB.any）

```swift
DTB.any.int64(any)       // → Int64?
DTB.any.int(any)         // → Int?
DTB.any.double(any)      // → Double?
DTB.any.cgFloat(any)     // → CGFloat?
```

Theme / UIKit 追加：

```swift
DTB.any.uiEdgeInsets(any)
DTB.any.cgSize(any)
DTB.any.cgVector(any)
DTB.any.rectCorner(any)
DTB.any.textAlignment(any)
DTB.any.fillRule(any) / lineCap(any) / lineJoin(any) / gradientLayerType(any)
```

### 专用 Convert

```swift
// String → 数值（失败返回 nil）
"123".dtb.int()?.value
"123".dtb.int64()?.value
"123.45".dtb.double()?.value
"abc".dtb.ns().value                 // NSString
"123".dtb.nsDecimal().value
"abc".dtb.attr().value               // NSMutableAttributedString

// 数值 → String
123.dtb.string().value
1.5.dtb.string().value
```

### NSString

```swift
"abc".dtb.ns()        // → DTB.Wrapper<NSString>
```

## Collection — 数组安全下标

```swift
let array = [1, 2, 3]

array.dtb[1]          // → Int?
array.dtb[99]         // → nil
array.dtb[0..<2]      // → ArraySlice<Int>
array.dtb[0...1]      // → ArraySlice<Int>
```

## 关联

- [[core]] — NumberCheckable / OptionalCheckable
- [[basic-utilities]] — 格式化 / 高保真
- [[factory]] — 值类型构造入口
