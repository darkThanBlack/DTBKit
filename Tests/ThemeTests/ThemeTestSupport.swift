//
//  ThemeTestSupport.swift
//  DTBKit_Tests
//
//  Created by Claude on 2026-12-01
//  Copyright © 2026 darkThanBlack. All rights reserved.
//
//  LICENSE: SAME AS REPOSITORY
//

import XCTest

func makeThemeTestBundle(_ files: [String: String]) throws -> Bundle {
    let data = try files.mapValues { value -> Data in
        guard let data = value.data(using: .utf8) else {
            throw NSError(domain: "dtb.theme.tests", code: -1)
        }
        return data
    }
    return try makeThemeTestBundle(data)
}

func makeThemeTestBundle(_ files: [String: Data]) throws -> Bundle {
    let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent("DTBKitThemeTests-\(UUID().uuidString).bundle", isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    let info = """
    <?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0"><dict><key>CFBundleIdentifier</key><string>dtb.theme.tests</string></dict></plist>
    """
    try Data(info.utf8).write(to: directory.appendingPathComponent("Info.plist"))
    for (name, data) in files {
        try data.write(to: directory.appendingPathComponent(name))
    }
    guard let bundle = Bundle(url: directory) else {
        throw NSError(domain: "dtb.theme.tests", code: -2)
    }
    return bundle
}

func removeThemeTestBundle(_ bundle: Bundle) {
    try? FileManager.default.removeItem(at: bundle.bundleURL)
}
