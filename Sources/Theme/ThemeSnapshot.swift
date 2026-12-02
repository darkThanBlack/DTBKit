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

    /// 
    public struct ThemeSnapshot {

        public let colors: [String: [String: UIColor]]

        public let strings: [String: [String: String]]

        public let fonts: Set<String>

        public let styles: [String: [String: Any]]
    }
}
