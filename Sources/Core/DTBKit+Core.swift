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
import CoreGraphics

//MARK: - Candy

extension DTB {
    
    /// Memory dict / App data / etc.
    ///
    /// 应用级存储单例
    public static let app = AppManager.shared
    
    /// LLDB Console, replacement for ``Swift.print``
    ///
    /// 日志出口收束
    public static let console = ConsoleManager.shared
    
    /// Try adjust from 'Any'
    ///
    /// 松散转换，仅在类型确定时使用，确保仔细阅读源码和用例
    public static let `any` = AnyConvert()
}

//MARK: - DTB.Kitable

extension NSObject: DTB.Kitable {}

// MARK: - DTB.Structable

extension Int: DTB.Structable {}

extension Int8: DTB.Structable {}

extension Int16: DTB.Structable {}

extension Int32: DTB.Structable {}

extension Int64: DTB.Structable {}

extension Float: DTB.Structable {}

extension Double: DTB.Structable {}

extension String: DTB.Structable {}

extension CGFloat: DTB.Structable {}

extension Decimal: DTB.Structable {}

extension Array: DTB.Structable {}

extension Data: DTB.Structable {}
