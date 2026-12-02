# 第三方库集成

## 图片加载（二选一）

`Kingfisher` 与 `SDWebImage` 是互斥选型：两者都要实现同一组 Provider Key，业务只需注册其中一个。

| Key | 协议 |
|---|---|
| `remoteImageKey` | `RemoteImageProvider` |
| `imageViewSetImageKey` | `ImageViewSetImageProvider` |
| `buttonSetImageKey` | `ButtonSetImageProvider` |

## Kingfisher

### Provider 实现

```swift
DTB.KFRemoteImageProvider()
DTB.KFImageViewSetImageProvider()
DTB.KFButtonSetImageProvider()
DTB.KFCacheProvider()
```

### 注册

```swift
DTB.Providers.register(DTB.KFRemoteImageProvider(), key: DTB.Providers.remoteImageKey)
DTB.Providers.register(DTB.KFImageViewSetImageProvider(), key: DTB.Providers.imageViewSetImageKey)
DTB.Providers.register(DTB.KFButtonSetImageProvider(), key: DTB.Providers.buttonSetImageKey)
DTB.DiskCacheManager.shared.registerDiskProviders([DTB.KFCacheProvider()])
```

### 使用

```swift
UIImage.dtb.remote(url)
imageView.dtb.setImage(with: url, placeholder: placeholder)
button.dtb.setImage(with: url, placeholder: placeholder)
```

## SDWebImage

### Provider 实现

```swift
DTB.SDRemoteImageProvider()
DTB.SDImageViewSetImageProvider()
DTB.SDButtonSetImageProvider()
DTB.SDCacheProvider()
```

### 注册

```swift
DTB.Providers.register(DTB.SDRemoteImageProvider(), key: DTB.Providers.remoteImageKey)
DTB.Providers.register(DTB.SDImageViewSetImageProvider(), key: DTB.Providers.imageViewSetImageKey)
DTB.Providers.register(DTB.SDButtonSetImageProvider(), key: DTB.Providers.buttonSetImageKey)
DTB.DiskCacheManager.shared.registerDiskProviders([DTB.SDCacheProvider()])
```

### 使用

与 Kingfisher 完全一致——调用点只认 Key，不认具体库。

## ObjectMapper

### Transform 实现

```swift
DTB.LongTransform
DTB.LongListTransform
DTB.DoubleTransform
DTB.DictTransform
DTB.GenericTransform
```

都是 `TransformType`，用于把 JSON 的字符串 / 数字宽松转成目标类型：

```swift
class Model: Mappable {
    var id: Int64 = 0
    var score: Double = 0

    required init?(map: Map) {}

    func mapping(map: Map) {
        id    <- (map["id"], DTB.LongTransform())
        score <- (map["score"], DTB.DoubleTransform())
    }
}
```

## 注意

- 远程图片的三个 Key 必须与所选库对应，不要混注册
- 缓存 Provider 需要在 `DiskCacheManager` 中注册后才会进入「总缓存大小 / 清理」统计
- `Kingfisher` / `SDWebImage` 都依赖 `Basic` 的 Provider 协议，单独引入 `DTBKit/Kingfisher` 或 `DTBKit/SDWebImage` 即可

## 关联

- [[basic]] — 远程图片收束入口
- [[basic-utilities]] — 磁盘缓存
- [[../concepts/provider]] — Provider 注册
