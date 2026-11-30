//
//  DefaultI18NProvider.swift
//  DTBKit
//
//  Created by moonShadow on 2025/9/26
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//

import UIKit

extension DTB.DefaultI18NProvider: DTB.Providers.StringProvider {

    @inline(__always)
    public func create(_ param: Any?) -> String {
        return query(param as? String ?? "")
    }

    @inline(__always)
    public func create(format key: String, _ args: [String]) -> String {
        return query(format: key, args)
    }
}

extension DTB {

    final class DefaultI18NProvider {

        init() {}

        private var currentLanguageKey: String = ""

        private(set) var mapper: [String: [String: String]] = [:]

        func reload(language: DTB.LanguageMode) {
            currentLanguageKey = language.key
            i18nMapParser()
        }

        func query(_ key: String) -> String {
            if let value = mapper[key]?[currentLanguageKey] {
                return value
            }
            DTB.console.error("missing key=\(key)")
            return "\(key)"
        }

        func query(format key: String, _ args: String...) -> String {
            return query(format: key, args)
        }

        func query(format key: String, _ args: [String]) -> String {
            guard var result = mapper[key]?[currentLanguageKey] else {
                DTB.console.error("missing key=\(key)")
                return "\(key)"
            }
            for (index, item) in args.enumerated() {
                result = result.replacingOccurrences(of: "${\(index)}", with: item)
            }
            return result
        }

        private func getMapperBy(key: String, in bundle: Bundle) -> [String: String]? {
            guard let filePath = bundle.path(forResource: "string_\(key)", ofType: "json"),
                  FileManager.default.fileExists(atPath: filePath),
                  let data = try? Data(contentsOf: URL(fileURLWithPath: filePath)),
                  let dict = (try? JSONSerialization.jsonObject(with: data, options: [])) as? [String: String],
                  dict.isEmpty == false else {
                return nil
            }
            return dict
        }

        private func i18nMapParser() {
            mapper.removeAll()
            for bundle in DTB.ThemeManager.shared.bundles.reversed() {
                for language in DTB.LanguageMode.supported {
                    guard let dict = getMapperBy(key: language.rawValue, in: bundle) else { continue }
                    for (key, value) in dict {
                        mapper[key, default: [:]][language.rawValue] = value
                    }
                }
            }
        }
    }
}
