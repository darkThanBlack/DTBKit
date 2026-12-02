//
//  DTBKit.swift
//  DTBKit
//
//  Created by moonShadow on 2023/6/28
//  Copyright © 2023 darkThanBlack. All rights reserved.
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//

import Foundation

/// Static "namespace".
///
/// Inspired by [KingFisher.KF](https://github.com/onevcat/Kingfisher)
public enum DTB {}

//MARK: - DTB.Wrapper

extension DTB {
    
    /// Mainly instance "wrapper".
    @dynamicMemberLookup
    public struct Wrapper<Base> {
        public let me: Base
        public init(_ value: Base) { self.me = value }
        
        /// Default "unbox", use it to get actual value.
        ///
        /// e.g.
        /// ```
        /// let label = UILabel().dtb.text("title").value
        /// ```
        @inline(__always)
        public var value: Base { return me }
    }
    
    /// Mainly static "wrapper".
    public struct StaticWrapper<T> {
        public init() {}
    }
}

//MARK: - Protocol

extension DTB {
    
    /// Indicate which one implements the namespace for class.
    public protocol Kitable: AnyObject {}
    
    /// Indicate which one implements the namespace for struct.
    public protocol Structable {}
}

extension DTB.Kitable {
    
    /// Namespace for instance method.
    ///
    /// e.g.
    /// ```
    /// UIView().dtb
    /// ```
    @inline(__always)
    public var dtb: DTB.Wrapper<Self> {
        return DTB.Wrapper(self)
    }
    
    /// Namespace for static method.
    ///
    /// e.g.
    /// ```
    /// UIView.dtb
    /// ```
    @inline(__always)
    public static var dtb: DTB.StaticWrapper<Self> {
        return DTB.StaticWrapper()
    }
}

extension DTB.Structable {
    
    /// Namespace for instance method.
    ///
    /// e.g.
    /// ```
    /// "text".dtb
    /// ```
    @inline(__always)
    public var dtb: DTB.Wrapper<Self> {
        return DTB.Wrapper(self)
    }
    
    /// Namespace for static method.
    ///
    /// e.g.
    /// ```
    /// String.dtb
    /// ```
    @inline(__always)
    public static var dtb: DTB.StaticWrapper<Self> {
        return DTB.StaticWrapper()
    }
}

//MARK: - Dynamic chainable

/// KeyPath-based property chaining for reference types, class only.
extension DTB.Wrapper where Base: AnyObject {
    
    public subscript<Value>(dynamicMember keyPath: ReferenceWritableKeyPath<Base, Value>) -> ((Value) -> DTB.Wrapper<Base>) {
        var subject = me
        return { value in
            subject[keyPath: keyPath] = value
            return self
        }
    }
}
