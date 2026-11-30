//
//  ThemeContext.swift
//  DTBKit
//
//  Created by moonShadow on 2026/11/30
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//

import Foundation

extension DTB {

    public struct ThemeContext: Codable {

        public var colorMode: ColorMode

        public init(colorMode: ColorMode = .followSystem) {
            self.colorMode = colorMode
        }
    }
}
