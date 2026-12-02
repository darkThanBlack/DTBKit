//
//  ConstKey.swift
//  DTBKit
//
//  Created by moonShadow on 2025/3/25
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//


import Foundation

extension DTB {
    
    /// Represents a `Key` with an associated generic value type.
    ///
    /// 静态常量与类型绑定
    ///
    /// e.g.
    /// ```
    /// let key = DTB.ConstKey<[String: Any]>("myUserDefaultsKey")
    ///
    /// ```
    /// - Parameter key: Falls back to a UUID for local temporary storage. No hash.
    ///
    /// Inspired by [DefaultsKit](https://github.com/nmdias/DefaultsKit)
    public struct ConstKey<ValueType> {
        
        public let key_: String
        
        public init(_ key: String = UUID().uuidString) {
            self.key_ = key
        }
    }
}
