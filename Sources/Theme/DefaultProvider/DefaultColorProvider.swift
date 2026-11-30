//
//  ColorManager.swift
//  DTBKit
//
//  Created by moonShadow on 2025/9/26
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//

import UIKit

/// 默认 ColorProvider 实现
extension DTB.DefaultColorProvider: DTB.Providers.ColorProvider {
    
    /// 实现 ColorProvider 协议
    @inline(__always)
    public func create(_ param: Any?) -> UIColor? {
        if let key = param as? String {
            if let result = mapper[key]?[currentStyleKey] {
                return result
            }
            DTB.console.error("color: missing key=\(param ?? "")")
        }
        if let result = UIColor.dtb.anyHex(param) {
            return result
        }
        return nil
    }
}

extension DTB {
    
    /// 颜色管理器
    ///
    /// 对应 "colors.json" 文件
    final class DefaultColorProvider {
        
        init() {}
        
        private var currentStyleKey: String = ""
        
        private let autoDarkEnabled: Bool = true
        
        private(set) var mapper: [String: [String: UIColor]] = [:]
        
        func reload(mode: DTB.ColorMode) {
            currentStyleKey = mode.key
            
            colorMapParser()
        }
        
        // MARK: - Parser
        
        @objc private func colorMapParser() {
            mapper.removeAll()
            
            // 尾→头遍历：默认主题包（尾）先写入，业务 bundle（头）后写入覆盖
            for bundle in DTB.ThemeManager.shared.bundles.reversed() {
                guard let fileUrl = bundle.url(forResource: "colors", withExtension: "json") else {
                    continue
                }
                guard let data = try? Data(contentsOf: fileUrl),
                      let rawDict = (try? JSONSerialization.jsonObject(with: data, options: [])) as? [String: Any] else {
                    console.error("color: colors.json parse fail")
                    continue
                }
                
                rawDict.forEach { key, value in
                    // 没有指定，只有一个默认颜色
                    if let hexString = value as? String,
                       let color = UIColor.dtb.anyHex(hexString) {
                        var result: [String: UIColor] = [DTB.ColorMode.light.key: color]
                        // 自动推算深色模式颜色
                        if autoDarkEnabled {
                            result[DTB.ColorMode.dark.key] = color.dtb.luminanceInvertedColor()
                        }
                        self.mapper[key] = result
                        return
                    }
                    
                    // 有具体指定
                    if let dict = value as? [String: String] {
                        var result: [String: UIColor] = [:]
                        dict.forEach({ result[$0.key] = UIColor.dtb.anyHex($0.value) })
                        
                        // 没有提供默认值 light，整个忽略
                        guard let light = result[DTB.ColorMode.light.key] else {
                            return console.error("color: light style is empty, key=\(key)")
                        }
                        // 如果没有设置，再自动推算
                        if result[DTB.ColorMode.dark.key] == nil, autoDarkEnabled {
                            result[DTB.ColorMode.dark.key] = light.dtb.luminanceInvertedColor()
                        }
                        self.mapper[key] = result
                        return
                    }
                    
                    console.error("color: value parse failed, key=\(key)")
                }
            }
        }
        
    }
    
}
