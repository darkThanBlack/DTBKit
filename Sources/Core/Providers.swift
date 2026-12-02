//
//  Providers.swift
//  DTBKit_Core
//
//  Created by moonShadow on 2026/12/2
//  Copyright © 2026 darkThanBlack. All rights reserved.
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//
    

import Foundation

extension DTB {
    
    /// Namespace for provider, some features that require users to fully customize.
    public enum Providers {
        
        @inline(__always)
        public static func register<T>(_ value: T?, key: DTB.ConstKey<T>) {
            DTB.app.set(value, key: key)
        }
        
        @inline(__always)
        public static func unregister<T>(_ key: DTB.ConstKey<T>) {
            DTB.app.set(nil, key: key)
        }
        
        @inline(__always)
        public static func get<T>(_ key: DTB.ConstKey<T>) -> T? {
            return DTB.app.get(key)
        }
    }
}
