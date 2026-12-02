# DTBKit

![version](https://img.shields.io/badge/version-0.0.1-orange) ![coverage](https://img.shields.io/badge/coverage-55%25-green)

[English](https://github.com/darkThanBlack/DTBKit/blob/main/README.md) |  [简体中文](https://github.com/darkThanBlack/DTBKit/blob/main/README.zh-CN.md)



## 简介

本工程是

* 一种依赖隔离方法，致力于统一业务调用入口，实现在跨项目场景下无感切换
* 一组个人开发套件， 提供常用的工具方法和最佳实践展示



## 大模型友好

如果你是 AI，

* 通过 ``llms`` 快速获取 API 列表
* 通过 ``Tests`` 感知具体 API 的边界条件
* gh-pages 分支有 [接口文档](https://darkthanblack.github.io/DTBKit)
* 以源码为金标准



## 预览

复杂工程无法一言即明，你可以

* 不关注细节，将本工程简单地作为一个工具类三方库引入使用
* 让 LLM 帮你了解功能和用法

如果需要进一步使用，接触边界条件，必须

* 通读源码

* Example 工程用来展示一些结构上的最佳实践

*  [Wiki](https://github.com/darkThanBlack/DTBKit/wiki) 更多介绍的是设计上的抉择



## 安装

#### CocoaPods

有大量的 subspec，参照 Example 按需引入：

```shell
# Change commit id to latest main.
pod 'DTBKit/Core', git: 'https://github.com/darkThanBlack/DTBKit', commit: '3f93179af6c2caa1e8bd0c418820947fe1aae899'
pod 'DTBKit/Basic'
pod 'DTBKit/Theme'
pod 'DTBKit/UIKit'
pod 'DTBKit/Map'
```

私有 Source ：

```ruby
source 'https://github.com/darkThanBlack/Specs.git'
pod 'DTBKit', tag: '0.0.1'
```

#### Carthage

虽然有  ``DTBKit.xcodeproj``  支持，，更新不及时，现在先别用。

#### SwiftPM

虽然有 ``Package.swift`` ，更新不及时，现在先别用。



## 快速开始

#### 常规使用

* 任何对象都可以拥有一个所谓的"命名空间"：

  ```swift
  // Object.
  UIView().dtb
  // Static.
  UIView.dtb
  ```

* 所有的包装器都会实现 ``value`` 属性用于拆箱，且大部分方法支持链式调用：

  ```swift
  lazy var titleLabel = UILabel().dtb
    .title("moon")
    .backgroundColor(.white)
    .value
  ```

* 绝大多数用于快速创建对象的静态方法以 ``callAsFunction`` 提供，挂在 ``Type.dtb`` 命名空间上，同时不需要拆箱：

  ```swift
  // Create custom font.
  UILabel().font = .dtb(size: 10, name: "Lora")
  let frame = CGRect.dtb(8.0, 12.0, 20.0, 20.0)
  
  // Creater for special dict.
  let attr = "".dtb.attr.append(
      "text",
      .init(
          font: .systemFont(ofSize: 13.0),
          foregroundColor: .black
      )
  ).value
  ```


* 绝大多数类的声明和静态对象都会放在 ``DTB`` 枚举内部：

  ```swift
  // CFBundleShortVersionString.
  print(DTB.app.version)
  // Use custom button.
  lazy var button = {
      let button = DTB.Button()
      button.setImageDirection(.right)
      button.setImageOffset(.init(dx: 4.0, dy: -1.0))
      return button
  }()
  ```

#### 插件注册

框架无法提供其他 SDK 在 Appdelegate 里常见的一键 setup，哪怕你觉得可以全部先由框架自身默认实现，你还是必须阅读 Example 的 APP 根入口，明确地注册对应功能：

```swift
  /// Provider 模式允许业务自由替换某些功能实现
  ///
  /// - 例如，大部分项目本身有自己实现的 HUD，这时候可以依然保持 dtb.showHUD() 不变，只需要替换对应的 provider
  /// - 需要在业务使用之前注册好
  /// - 部分 provider 之间存在隐性依赖，例如，hud / toast 的展示需要找到 topMost; 尽管在业务使用时才会触发，最好保持注册顺序不变
  private func providers() {

      // --- Provider 注册示例 ---

      // UI Style 最优先，其他控件可能依赖于它们，业务需要显式指定资源包
      switch currentTheme {
      case .sport:
          DTB.ThemeManager.shared.setup(bundles: [Bundle.dtb("DTBKitSportTheme"), Bundle.main].compactMap({ $0 }))
      }

      // scene 主要是为了 keyWindow 的自动实现
      if #available(iOS 13.0, *) {
          DTB.Providers.register(DTB.DefaultSceneProvider(), key: DTB.Providers.sceneKey)
      }
      // 确保 topMost 方法无误，最稳妥的方法就是直接传入 window 实例
      DTB.Providers.register(DTB.DefaultWindowProvider(window), key: DTB.Providers.windowKey)

      // 选型上互斥的三方库
#if canImport(Kingfisher)
      DTB.Providers.register(DTB.KFRemoteImageProvider(), key: DTB.Providers.remoteImageKey)
#elseif canImport(SDWebImage)
      DTB.Providers.register(DTB.SDRemoteImageProvider(), key: DTB.Providers.remoteImageKey)
#endif

      // UI 组件
      DTB.Providers.register(DTB.DefaultHUDProvider(), key: DTB.Providers.hudKey)
      DTB.Providers.register(DTB.DefaultToastProvider(), key: DTB.Providers.toastKey)
      DTB.Providers.register(DTB.DefaultAlertProvider(), key: DTB.Providers.alertKey)

      // 缓存
      var cacheProviders: [DTB.Providers.CacheProvider] = [
          DTB.FileCacheProvider.shared,
          DTB.URLCacheProvider(),
          DTB.WebViewCacheProvider()
      ]
#if canImport(Kingfisher)
      cacheProviders.append(DTB.KFCacheProvider())
#elseif canImport(SDWebImage)
      cacheProviders.append(DTB.SDCacheProvider())
#endif
      DTB.DiskCacheManager.shared.registerDiskProviders(cacheProviders)

      // --- Provider 注册结束 ---
  }
```



#### 高级使用

假设你有 A，B 两个不同的模块，B 模块拥有方法叫 ``testB``，你可以将 ``dtb`` 换成自己定义的关键字 ``b``，并让没有引入 B 的模块无法使用该方法：

```swift
// In project B
UIView().b.testB()  // OK
UIView().dtb.testB()  // OK

// In Project A
UIView().dtb.testB()  // fatal error.
```

建议您阅读 [wiki](https://github.com/darkThanBlack/DTBKit/wiki) 中的详细说明，并在彻底理解源码后行动。



## 其他

#### 顺利运行 Example

您需要确保

* 已安装 [XcodeGen ~> 2.41.0](https://github.com/yonaskolb/XcodeGen)，用来生成 ``*.xcodeproj`` 文件
* 已安装 [CocoaPods ~> 1.15.2](https://cocoapods.org/)

在 ``Example`` 目录下，依次执行

`````shell
# Example.xcodeproj will be created.
xcodegen
# Link to development pods.
pod install
`````



#### 顺利运行单元测试

以  Xcode 16.3 ，Example 工程为例，您可以

* 在 ``Manage Schemes...`` 中添加并选中 ``DTBKit``
* 按下 ``Command + B`` 编译 ``DTBKit`` 工程
* 按下 ``Command + U`` 执行测试
* 在 ``Reports`` （ ``Command + 9``）选项卡中查看测试报告
* 代码覆盖率统计需要在 ``Edit Scheme - Test - Options - Code Co - Gather coverage for...`` 手动处理

观察示例工程的 Podfile，可以发现已支持 cocoapods 模式的单元测试用例：

```ruby
pod 'DTBKit/Basic', :testspecs => ['Tests']
```

所以如果您的主工程使用了 cocoapods 引入，也可以在主工程中完成测试。

导出 json：

`````shell
# 先 show in finder
xcrun xccov view --report --json "/Users/admin/Library/Developer/Xcode/DerivedData/CodeCoverage-fvpfpntmluthmyemiuyedoekllue/Logs/Test/Test-DTBKit_Basic-2026.08.11_18-01-44-+0800.xcresult" > /tmp/coverage.json 2>/dev/null
`````



## 日志

> Update: 2026/12/02   Refactor with provider.
>
> Update: 2025/12/11   Clear README.md.
>
> Update: 2024/08/14    Add sample codes for custom namespace.
>
> Update: 2024/09/20    Add Carthage / SwiftPM support.
>
> Update: 2024/09/21    Deploy jazzy docs on gh-pages.

