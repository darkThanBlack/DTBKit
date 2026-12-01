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
    
    ///
    public struct ThemeContext: Codable {

        public var colorMode: ColorMode

        public var language: LanguageMode

        public init(colorMode: ColorMode = .followSystem, language: LanguageMode = .followSystem) {
            self.colorMode = colorMode
            self.language = language
        }

        private enum CodingKeys: String, CodingKey {
            case colorMode, language
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            colorMode = try container.decodeIfPresent(ColorMode.self, forKey: .colorMode) ?? .followSystem
            language = try container.decodeIfPresent(LanguageMode.self, forKey: .language) ?? .followSystem
        }
    }
}
