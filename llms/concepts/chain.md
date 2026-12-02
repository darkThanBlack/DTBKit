# 链式语法与构造入口

## 实例链式（`@dynamicMemberLookup`）

`DTB.Wrapper` 对引用类型提供 keyPath 写入，方法返回值仍是 `DTB.Wrapper`，可连续调用：

```swift
UIView().dtb
    .backgroundColor(.white)
    .isHidden(false)
    .value

UIImageView().dtb
    .image(image)
    .tintColor(.red)
    .contentMode(.scaleAspectFill)
    .value

UILabel().dtb
    .text("hello")
    .font(.systemFont(ofSize: 13))
    .textColor(.black)
    .value
```

实现位于 Core 的 `DTB.Wrapper`：

```swift
extension DTB.Wrapper where Base: AnyObject {
    public subscript<Value>(dynamicMember keyPath: ReferenceWritableKeyPath<Base, Value>)
        -> ((Value) -> DTB.Wrapper<Base>)
}
```

不需要为每个属性单独写链式方法。

## 静态取值与构造（`callAsFunction`）

`Type.dtb` 是 `DTB.StaticWrapper<Type>` 实例，实现 `callAsFunction` 后可直接调用。构造与按 key / 路径查找共用这个入口：

```swift
// 值类型构造
UIEdgeInsets.dtb(all: 8)
CGSize.dtb(320, 480)
CGRect.dtb(0, 0, 100, 50)
Date.dtb(s: 1764000000)
NSError.dtb("网络错误", code: 404)
NSDecimalNumber.dtb("123.45")

// 主题 / 资源查找
UIColor.dtb("dtb.bg")
UIColor.dtb(nullable: "dtb.bg")
UIFont.dtb(size: 13.0, weight: .medium)
String.dtb(format: "dtb.deep.disk.load.time", "12:00")
Bundle.dtb("DTBKitSportTheme")

// 字面量色值仍走语义名
UIColor.dtb.hex("#FF0000")
UIColor.dtb.hex(argb: 0xFF000000)
```

详见 [[../modules/factory]] 与各模块文档。


## 关联

- [[namespace]] — 链式语法基于命名空间系统
- [[../modules/factory]] — 系统类型构造入口
