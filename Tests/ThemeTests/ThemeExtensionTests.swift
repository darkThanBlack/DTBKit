//
//  ThemeExtensionTests.swift
//  DTBKit_Tests
//
//  Created by Claude on 2026-12-02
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

final class ThemeExtensionTests: XCTestCase {

    private var temporaryBundle: Bundle?

    override func tearDown() {
        if let temporaryBundle = temporaryBundle {
            removeThemeTestBundle(temporaryBundle)
        }
        temporaryBundle = nil
        DTB.ThemeManager.shared.setup(bundles: [.main])
        super.tearDown()
    }

    func testStringLookup() throws {
        let bundle = try makeThemeTestBundle([
            "string_zh.json": ##"{"dtb.a":"中文","dtb.hello":"Hello ${0}"}"##
        ])
        temporaryBundle = bundle
        DTB.ThemeManager.shared.setup(bundles: [bundle])
        DTB.ThemeManager.shared.update(language: .zh)

        XCTAssertEqual(String.dtb("dtb.a"), "中文")
        XCTAssertEqual(String.dtb(format: "dtb.hello", "Tom"), "Hello Tom")
    }

    func testStringLookupWithoutProvider() {
        DTB.ThemeManager.shared.setup(bundles: [.main])
        DTB.Providers.unregister(DTB.Providers.stringKey)

        XCTAssertEqual(String.dtb("dtb.a"), "")
        XCTAssertEqual(String.dtb(format: "dtb.a", "x"), "")
    }

    func testFontLookup() {
        DTB.ThemeManager.shared.setup(bundles: [.main])

        let font = UIFont.dtb(size: 20, weight: .bold)
        XCTAssertEqual(font.pointSize, 20)

        let dict = UIFont.dtb(["size": 16, "weight": "medium"])
        XCTAssertEqual(dict.pointSize, 16)

        let scalar = UIFont.dtb(15.0)
        XCTAssertEqual(scalar.pointSize, 15)
    }

    func testFontLookupWithoutProvider() {
        DTB.ThemeManager.shared.setup(bundles: [.main])
        DTB.Providers.unregister(DTB.Providers.fontKey)

        XCTAssertEqual(UIFont.dtb("bogus").pointSize, 13)
        XCTAssertEqual(UIFont.dtb(size: 20).pointSize, 13)
    }

    func testLabelTextStyle() {
        DTB.ThemeManager.shared.setup(bundles: [.main])

        let label = UILabel()
        label.dtb.textStyle([
            "font": ["size": 18, "weight": "bold"],
            "textColor": "#FF0000"
        ])

        XCTAssertEqual(label.numberOfLines, 0)
        XCTAssertEqual(label.font?.pointSize, 18)
        XCTAssertEqual(label.textColor, UIColor.dtb.hex("FF0000"))
    }

    func testLabelTextStyleIgnoresInvalidValue() {
        DTB.ThemeManager.shared.setup(bundles: [.main])

        let label = UILabel()
        label.numberOfLines = 2
        label.font = UIFont.systemFont(ofSize: 9)
        label.textColor = .blue
        let font = label.font
        let color = label.textColor

        label.dtb.textStyle(nil)

        XCTAssertEqual(label.numberOfLines, 2)
        XCTAssertEqual(label.font, font)
        XCTAssertEqual(label.textColor, color)
    }
}
