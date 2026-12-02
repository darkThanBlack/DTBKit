//
//  ConsoleProvider.swift
//  DTBKit
//
//  Created by moonShadow on 2026/11/5
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//


import Foundation

extension DTB.Providers {
    
    public static let consoleKey = DTB.ConstKey<any ConsoleProvider>("dtb.providers.console")
    
    /// Console output provider.
    ///
    /// 接管 ``ConsoleManager`` 的日志、错误与断言输出。
    public protocol ConsoleProvider: AnyObject {
        
        func log(_ item: Any, file: String, line: Int, function: String)
        
        func error(_ item: Any?, file: String, line: Int, function: String)
        
        func assert(_ item: Any?, file: String, line: Int, function: String)
    }
}
