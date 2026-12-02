//
//  Weaker.swift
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
    
    /// Weak "wrapper".
    ///
    /// 让容器可以持有弱引用
    public class Weaker<T: AnyObject> {
        
        public weak var value: T?
        
        public init(_ value: T? = nil) {
            self.value = value
        }
    }
}
