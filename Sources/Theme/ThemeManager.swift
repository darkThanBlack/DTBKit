//
//  ThemeManager.swift
//  DTBKit
//
//  Created by moonShadow on 2025/9/26
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//

import UIKit

extension DTB {
    
    /// 主题管理器，根据其他 manager 的复杂程度来决定要不要实现
    public class ThemeManager {
        
        public static let shared = ThemeManager()
        
        private let contextKey = DTB.ConstKey<DTB.ThemeContext>("DTBKitThemeContextKey")
        
        public private(set) var context = ThemeContext()
        
        private init() {
            if let data = UserDefaults.standard.data(forKey: contextKey.key_),
               let ctx = try? JSONDecoder().decode(DTB.ThemeContext.self, from: data) {
                context = ctx
            }
        }
        
        private let color = DefaultColorProvider()
        
        private let i18n = DefaultI18NProvider()
        
        private let font = DefaultFontProvider()
        
        private let styles = DefaultStylesProvider()
        
        /// 有序 bundle 链：头部优先（后覆盖），业务自己的 bundle 放前面，默认主题包放后面。
        ///
        /// 各 reader 遍历顺序约定：
        /// - 颜色 / 字符串 / 样式：`reversed()` 遍历（尾先填、头后填 = 头覆盖尾）
        /// - 字体 / 图片：正序遍历（先来先赢 = 头优先）
        public private(set) var bundles: [Bundle] = [.main]
        
        public var colorMapper: [String: [String: UIColor]] {
            return color.mapper
        }
        
        public var stringMapper: [String: [String: String]] {
            return i18n.mapper
        }
        
        public var customFontNames: Set<String> {
            return font.customFontNames
        }
        
        public var styleMapper: [String: [String: Any]] {
            return styles.mapper
        }

        public func setup(bundles: [Bundle] = []) {
            self.bundles = bundles.isEmpty ? [.main] : bundles
            
            DTB.Providers.register(color, key: DTB.Providers.colorKey)
            DTB.Providers.register(i18n, key: DTB.Providers.stringKey)
            DTB.Providers.register(font, key: DTB.Providers.fontKey)
            DTB.Providers.register(styles, key: DTB.Providers.stylesKey)
            
            if DTB.Providers.get(DTB.Providers.localImageKey) == nil {
                DTB.Providers.register(DTB.DefaultLocalImageProvider(), key: DTB.Providers.localImageKey)
            }
            
            font.reload()
            
            reloadData()
        }
        
        public func updateContext(_ context: DTB.ThemeContext) {
            self.context = context
            saveContext()
            reloadData()
        }
        
        public func update(colorMode: DTB.ColorMode) {
            context.colorMode = colorMode
            saveContext()
            reloadData()
        }
        
        public func update(language: DTB.LanguageMode) {
            context.language = language
            saveContext()
            i18n.reload(language: language)
        }
        
        private func saveContext() {
            guard let data = try? JSONEncoder().encode(context) else { return }
            UserDefaults.standard.set(data, forKey: contextKey.key_)
        }
        
        /// 1>由于 style 之间有依赖，顺序不能乱  2>发生变化时整体刷新
        public func reloadData() {
            // 颜色
            color.reload(mode: context.colorMode)
            // 国际化字符串
            i18n.reload(language: context.language)
            // Styles 里的具体字段解析依赖于前面的 provider
            styles.reload()
        }
        
    }
    
}
