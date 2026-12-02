//
//  LanguageMode.swift
//  DTBKit
//
//  Created by moonShadow on 2026/11/30
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//

import UIKit

extension DTB {
    
    ///
    @frozen
    public enum LanguageMode: String, CaseIterable, Codable {

        case followSystem, zh, en

        public static let supported: [DTB.LanguageMode] = [.zh, .en]

        private static func systemLanguageCodes() -> [String] {
            var result: [String] = []
            if #available(iOS 16, *) {
                result.append(Locale.current.language.minimalIdentifier)
            }
            if let first = Locale.preferredLanguages.first {
                result.append(first)
            }
            return result
        }

        /// e.g: "zh-Hans-US" => ["zh-Hans-US","zh-Hans", "zh"]; separator:  bcp47 == "-", icu / cldr == "_", Locale.IdentifierType
        private func systemLanguageKey() -> String? {
            for code in Self.systemLanguageCodes() {
                let prefix = code.split(whereSeparator: { $0 == "-" || $0 == "_" }).first.map(String.init) ?? code
                if let mode = DTB.LanguageMode(rawValue: prefix) {
                    return mode.rawValue
                }
            }
            return nil
        }

        public var key: String {
            switch self {
            case .followSystem:
                return systemLanguageKey() ?? "zh"
            case .zh, .en:
                return rawValue
            }
        }
    }
}
