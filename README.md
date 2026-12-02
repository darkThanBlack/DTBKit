# DTBKit

![version](https://img.shields.io/badge/version-0.0.1-orange) ![coverage](https://img.shields.io/badge/coverage-55%25-green)

[English](https://github.com/darkThanBlack/DTBKit/blob/main/README.md) |  [简体中文](https://github.com/darkThanBlack/DTBKit/blob/main/README.zh-CN.md)



## Introduction

This project is

* a dependency-isolation approach that unifies the entry point of business calls, making cross-project switching transparent
* a personal development toolkit that provides common utilities and best-practice examples



## LLM-friendly

If you are an AI,

* use ``llms`` to get the API list quickly
* use ``Tests`` to learn the boundary conditions of a specific API
* the gh-pages branch hosts the [API documentation](https://darkthanblack.github.io/DTBKit)
* treat the source code as the source of truth



## Preview

A complex project cannot be explained in one sentence. You can

* ignore the details and use this project simply as a third-party utility library
* let an LLM explain the features and usage for you

If you need to go further and touch boundary conditions, you must

* read the source code thoroughly

* the Example project demonstrates some structural best practices

* the [Wiki](https://github.com/darkThanBlack/DTBKit/wiki) covers design decisions in more detail



## Installation

#### CocoaPods

There are many subspecs; add only what you need, following the Example:

```shell
# Change commit id to latest main.
pod 'DTBKit/Core', git: 'https://github.com/darkThanBlack/DTBKit', commit: '3f93179af6c2caa1e8bd0c418820947fe1aae899'
pod 'DTBKit/Basic'
pod 'DTBKit/Theme'
pod 'DTBKit/UIKit'
pod 'DTBKit/Map'
```

Private source:

```ruby
source 'https://github.com/darkThanBlack/Specs.git'
pod 'DTBKit', tag: '0.0.1'
```

#### Carthage

Although ``DTBKit.xcodeproj`` exists, it is not kept up to date. Don't use it for now.

#### SwiftPM

Although ``Package.swift`` exists, it is not kept up to date. Don't use it for now.



## Quick Start

#### General Usage

* Any object can have a "namespace":

  ```swift
  // Object.
  UIView().dtb
  // Static.
  UIView.dtb
  ```

* All wrappers implement ``value`` for unboxing, and most methods support chaining:

  ```swift
  lazy var titleLabel = UILabel().dtb
    .title("moon")
    .backgroundColor(.white)
    .value
  ```

* Most static methods for quickly creating objects are provided through ``callAsFunction`` on the ``Type.dtb`` namespace, and need no unboxing:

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


* Most class declarations and static objects live inside the ``DTB`` enum:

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

#### Provider Registration

The framework cannot provide the one-shot setup that other SDKs usually offer in AppDelegate. Even if you think the framework could default-implement everything, you still need to read the Example app's root entry and register the capabilities explicitly:

```swift
  /// The provider pattern lets the app replace some implementations freely.
  ///
  /// - For example, most projects have their own HUD implementation. You can keep dtb.showHUD() unchanged and only replace the corresponding provider.
  /// - Providers must be registered before the app uses them.
  /// - Some providers have implicit dependencies; for example, hud / toast need to find topMost. Although this only triggers at use time, it is best to keep the registration order unchanged.
  private func providers() {

      // --- Provider registration example ---

      // UI Style comes first; other controls may depend on it. The app must specify the resource bundle explicitly.
      switch currentTheme {
      case .sport:
          DTB.ThemeManager.shared.setup(bundles: [Bundle.dtb("DTBKitSportTheme"), Bundle.main].compactMap({ $0 }))
      }

      // scene is mainly for the automatic keyWindow implementation.
      if #available(iOS 13.0, *) {
          DTB.Providers.register(DTB.DefaultSceneProvider(), key: DTB.Providers.sceneKey)
      }
      // Make sure topMost is correct; the safest way is to pass the window instance directly.
      DTB.Providers.register(DTB.DefaultWindowProvider(window), key: DTB.Providers.windowKey)

      // Mutually exclusive third-party libraries.
#if canImport(Kingfisher)
      DTB.Providers.register(DTB.KFRemoteImageProvider(), key: DTB.Providers.remoteImageKey)
#elseif canImport(SDWebImage)
      DTB.Providers.register(DTB.SDRemoteImageProvider(), key: DTB.Providers.remoteImageKey)
#endif

      // UI components.
      DTB.Providers.register(DTB.DefaultHUDProvider(), key: DTB.Providers.hudKey)
      DTB.Providers.register(DTB.DefaultToastProvider(), key: DTB.Providers.toastKey)
      DTB.Providers.register(DTB.DefaultAlertProvider(), key: DTB.Providers.alertKey)

      // Cache.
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

      // --- End of provider registration ---
  }
```



#### Advanced Usage

Suppose you have two modules, A and B, and module B has a method called ``testB``. You can replace the ``dtb`` keyword with your own ``b``, so that modules which do not import B cannot use that method:

```swift
// In project B
UIView().b.testB()  // OK
UIView().dtb.testB()  // OK

// In Project A
UIView().dtb.testB()  // fatal error.
```

You are advised to read the detailed explanation in the [wiki](https://github.com/darkThanBlack/DTBKit/wiki) and act only after fully understanding the source code.



## Misc

#### Running the Example

Make sure you have

* installed [XcodeGen ~> 2.41.0](https://github.com/yonaskolb/XcodeGen), used to generate ``*.xcodeproj`` files
* installed [CocoaPods ~> 1.15.2](https://cocoapods.org/)

In the ``Example`` directory, run the following in order:

`````shell
# Example.xcodeproj will be created.
xcodegen
# Link to development pods.
pod install
`````



#### Running Unit Tests

Using Xcode 16.3 and the Example project as an example, you can

* add and select ``DTBKit`` in ``Manage Schemes...``
* press ``Command + B`` to build the ``DTBKit`` project
* press ``Command + U`` to run the tests
* view the test report in the ``Reports`` tab (``Command + 9``)
* code coverage must be enabled manually in ``Edit Scheme - Test - Options - Code Coverage - Gather coverage for...``

Looking at the Example project's Podfile, you can see that CocoaPods-mode unit tests are already supported:

```ruby
pod 'DTBKit/Basic', :testspecs => ['Tests']
```

So if your main project integrates through CocoaPods, you can also complete testing in your main project.

Export JSON:

`````shell
# Show in finder first
xcrun xccov view --report --json "/Users/admin/Library/Developer/Xcode/DerivedData/CodeCoverage-fvpfpntmluthmyemiuyedoekllue/Logs/Test/Test-DTBKit_Basic-2026.08.11_18-01-44-+0800.xcresult" > /tmp/coverage.json 2>/dev/null
`````



## Changelog

> Update: 2026/12/02   Refactor with provider.
>
> Update: 2025/12/11   Clear README.md.
>
> Update: 2024/08/14    Add sample codes for custom namespace.
>
> Update: 2024/09/20    Add Carthage / SwiftPM support.
>
> Update: 2024/09/21    Deploy jazzy docs on gh-pages.
