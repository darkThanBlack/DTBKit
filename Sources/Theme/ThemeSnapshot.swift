//
//  ThemeSnapshot.swift
//  DTBKit
//
//  Created by moonShadow on 2026/12/01
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//

import UIKit

extension DTB {

    /// 主题解析结果的调试快照
    struct ThemeSnapshot {

        let colors: [String: [String: UIColor]]

        let strings: [String: [String: String]]

        let fonts: Set<String>

        let styles: [String: [String: Any]]
    }
}
