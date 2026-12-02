//
//  Optional+DTBKit.swift
//  DTBKit
//
//  Created by moonShadow on 2025/12/25
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//

import Foundation

/// `a?.dtb.or()` not allowed.
extension Optional where Wrapped: DTB.OptionalCheckable {
    
    @inline(__always)
    public func dtb_or(_ def: Wrapped? = nil) -> Wrapped {
        guard let value = self, value.dtb_isInvalid() == false else {
            return def ?? Wrapped.dtb_defaultValue()
        }
        return value
    }
    
    @inline(__always)
    public func dtb_isInvalid() -> Bool {
        return self?.dtb_isInvalid() ?? true
    }
    
    @inline(__always)
    public func dtb_isValid() -> Bool {
        return !dtb_isInvalid()
    }
}

extension Optional where Wrapped: DTB.NumberCheckable {
    
    @inline(__always)
    public func dtb_isInvalidOrZero() -> Bool {
        return dtb_isInvalid() || (self?.dtb_isZero() ?? false)
    }
    
    @inline(__always)
    public func dtb_isPositive() -> Bool {
        return dtb_isValid() && (self?.dtb_isPositive() ?? false)
    }
    
    @inline(__always)
    public func dtb_isNegative() -> Bool {
        return dtb_isValid() && (self?.dtb_isNegative() ?? false)
    }
}
