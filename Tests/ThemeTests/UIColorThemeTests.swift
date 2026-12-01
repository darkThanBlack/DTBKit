//
//  UIColorThemeTests.swift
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

final class UIColorThemeTests: XCTestCase {

    func testHex() {
        XCTAssertEqual(UIColor.dtb.hex(0xFF0000), UIColor.red)
        XCTAssertEqual(UIColor.dtb.hex("FF0000"), UIColor.red)
        XCTAssertEqual(UIColor.dtb.hex("#FF0000"), UIColor.red)
        XCTAssertEqual(UIColor.dtb.hex("0xFF0000"), UIColor.red)
        XCTAssertEqual(UIColor.dtb.hex(argb: 0xFF00FF00), UIColor.green)
        XCTAssertEqual(UIColor.dtb.hex(argb: "#FF00FF00"), UIColor.green)
        XCTAssertEqual(UIColor.dtb.hex(rgba: 0xFF0000FF), UIColor.red)
        XCTAssertEqual(UIColor.dtb.hex(rgba: "#FF0000FF"), UIColor.red)
    }

    func testAnyHex() {
        XCTAssertEqual(UIColor.dtb.anyHex(Int64(0xFF0000)), UIColor.red)
        XCTAssertEqual(UIColor.dtb.anyHex("FF0000"), UIColor.red)
        XCTAssertEqual(UIColor.dtb.anyHex("#FF0000"), UIColor.red)
        XCTAssertEqual(UIColor.dtb.anyHex("0xFF0000"), UIColor.red)
        XCTAssertNotNil(UIColor.dtb.anyHex("FF0000.50"))
        XCTAssertNil(UIColor.dtb.anyHex("zzz"))
        XCTAssertNil(UIColor.dtb.anyHex(nil))
        XCTAssertNil(UIColor.dtb.anyHex(123))
    }

    func testLuminance() {
        XCTAssertTrue(UIColor.white.dtb.isLight())
        XCTAssertTrue(UIColor.black.dtb.isDark())
        XCTAssertGreaterThan(UIColor.white.dtb.luminance(), UIColor.black.dtb.luminance())
        XCTAssertNotEqual(UIColor.white.dtb.luminanceInvertedColor(), UIColor.white)
    }
}
