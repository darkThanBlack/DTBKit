//
//  UIFont+Basic.swift
//  DTBKit
//
//  Created by moonShadow on 2025/10/9
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//

import UIKit

extension DTB.StaticWrapper where T: UIFont {
    
    /// Create font with provider.
    ///
    /// 字体调用收束
    @inline(__always)
    public func create(_ param: Any?) -> UIFont {
        return DTB.Providers.get(DTB.Providers.fontKey)?.create(param) ?? .systemFont(ofSize: 13.0)
    }
    
    /// Create font with provider.
    ///
    /// 字体调用收束
    @inline(__always)
    public func create(size: CGFloat, weight: UIFont.Weight = .regular, name: String? = nil) -> UIFont {
        return create([
            "size": size,
            "weight": weight,
            "name": name ?? ""
        ])
    }
}
