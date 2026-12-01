//
//  ThemeModelTests.swift
//  DTBKit_Tests
//
//  Created by Claude on 2026-12-01
//  Copyright © 2026 darkThanBlack. All rights reserved.
//
//  LICENSE: SAME AS REPOSITORY
//

import XCTest

#if canImport(DTBKit)
@testable import DTBKit
#elseif canImport(DTBKit_Theme)
@testable import DTBKit_Theme
#endif

final class ThemeModelTests: XCTestCase {

    func testColorModeKey() {
        XCTAssertEqual(DTB.ColorMode.light.key, "light")
        XCTAssertEqual(DTB.ColorMode.dark.key, "dark")
        XCTAssertTrue(["light", "dark"].contains(DTB.ColorMode.followSystem.key))
        XCTAssertEqual(DTB.ColorMode.allCases, [.followSystem, .light, .dark])
    }

    func testLanguageModeKey() {
        XCTAssertEqual(DTB.LanguageMode.zh.key, "zh")
        XCTAssertEqual(DTB.LanguageMode.en.key, "en")
        XCTAssertTrue(["zh", "en", ""].contains(DTB.LanguageMode.followSystem.key))
        XCTAssertEqual(DTB.LanguageMode.supported, [.zh, .en])
    }

    func testContextRoundTrip() throws {
        let context = DTB.ThemeContext(colorMode: .dark, language: .zh)
        let data = try JSONEncoder().encode(context)
        let decoded = try JSONDecoder().decode(DTB.ThemeContext.self, from: data)
        XCTAssertEqual(decoded.colorMode, .dark)
        XCTAssertEqual(decoded.language, .zh)
    }

    func testContextDecodesLegacyPayload() throws {
        let data = Data(#"{"colorMode":"light"}"#.utf8)
        let decoded = try JSONDecoder().decode(DTB.ThemeContext.self, from: data)
        XCTAssertEqual(decoded.colorMode, .light)
        XCTAssertEqual(decoded.language, .followSystem)
    }

    func testContextDefault() {
        let context = DTB.ThemeContext()
        XCTAssertEqual(context.colorMode, .followSystem)
        XCTAssertEqual(context.language, .followSystem)
    }
}
