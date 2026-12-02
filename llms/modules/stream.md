# Stream — gzip

## 概述

`DTBKit/Stream` 依赖 `Basic`，提供 `Data` 的 gzip 压缩 / 解压。

## 使用

```swift
let compressed = try data.gzipped()
let original = try compressed.gunzipped()

try data.gzipped(level: .bestCompression)
try data.gunzipped(wBits: Gzip.maxWindowBits + 32)
```

## 类型

```swift
public enum Gzip {
    public static let maxWindowBits: Int32
}

public struct CompressionLevel {
    public static let defaultCompression: Self
    public static let bestCompression: Self
    public static let bestSpeed: Self
}

public struct GzipError: Swift.Error {
    public enum Kind: Equatable { ... }
    public let kind: Kind
    public let message: String
    public var localizedDescription: String
}

extension Data {
    public var isGzipped: Bool
    public func gzipped(level: CompressionLevel = .defaultCompression, wBits: Int32 = Gzip.maxWindowBits + 16) throws -> Data
    public func gunzipped(wBits: Int32 = Gzip.maxWindowBits + 32) throws -> Data
}
```

## 关联

- [[basic]] — 基础扩展
