//
//  ColorMode.swift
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
    public enum ColorMode: String, CaseIterable, Codable {

        case followSystem, light, dark

        private func systemColorStyle() -> String? {
            if #available(iOS 12.0, *) {
                if UIScreen.main.traitCollection.userInterfaceStyle == .dark {
                    return "dark"
                }
                if UIScreen.main.traitCollection.userInterfaceStyle == .light {
                    return "light"
                }
            }
            if let style = Bundle.main.infoDictionary?["UIUserInterfaceStyle"] as? String {
                if style.lowercased() == "dark" {
                    return "dark"
                }
                if style.lowercased() == "light" {
                    return "light"
                }
            }
            console.error("system color key not found.")
            return nil
        }

        public var key: String {
            switch self {
            case .followSystem:  return systemColorStyle() ?? "light"
            case .light:         return "light"
            case .dark:          return "dark"
            }
        }
    }
}
