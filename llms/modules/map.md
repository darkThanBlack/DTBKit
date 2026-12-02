# Map — 地图扩展

## 概述

`DTBKit/Map` 依赖 `Basic`，提供 WGS-84 / GCJ-02 / BD-09 坐标系转换、国内判断与距离计算。依赖 `CoreLocation` / `MapKit`。

## 核心类型

### CLLocationCoordinate2D 扩展

```swift
// 坐标来源标记 → 目标坐标
coord.dtb.isWGS.toGCJ
coord.dtb.isGCJ.toWGS
coord.dtb.isBD.toGCJ

// 也可直接取
coord.dtb.isWGS.toWGS
```

`DTBKitCoordinate2DTransfer` 持有来源坐标系，提供 `toWGS` / `toGCJ` / `toBD`。

### 静态转换（DTB.StaticWrapper）

```swift
CLLocationCoordinate2D.dtb.getGCJFromWGS(p)
CLLocationCoordinate2D.dtb.getWGSFromGCJ(p)
CLLocationCoordinate2D.dtb.getBDFromGCJ(p)
CLLocationCoordinate2D.dtb.getGCJFromBD(p)
CLLocationCoordinate2D.dtb.getBDFromWGS(p)
CLLocationCoordinate2D.dtb.getWGSFromBD(p)

CLLocationCoordinate2D.dtb.notInChina(p)          // → Bool
CLLocationCoordinate2D.dtb.distanceBetween(p1: p1, p2: p2)  // → CLLocationDistance
```

### MKMapView 缩放

```swift
mapView.dtb.getZoomLevel()             // → Int
mapView.dtb.setZoomLevel(12, animated: true)
```

## 关联

- [[basic]] — 基础扩展
