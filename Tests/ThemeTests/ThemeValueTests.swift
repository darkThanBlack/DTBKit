//
//  ThemeValueTests.swift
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

final class ThemeValueTests: XCTestCase {

    func testCornerRadiusRadii() {
        let bounds = CGRect(x: 0, y: 0, width: 100, height: 50)
        XCTAssertEqual(DTB.CornerRadiusStyle.none.radii(for: bounds), .zero)
        XCTAssertEqual(DTB.CornerRadiusStyle.fixed(8).radii(for: bounds), CGSize(width: 8, height: 8))
        XCTAssertEqual(DTB.CornerRadiusStyle.widthPercent(0.5).radii(for: bounds), CGSize(width: 50, height: 50))
        XCTAssertEqual(DTB.CornerRadiusStyle.heightPercent(0.5).radii(for: bounds), CGSize(width: 25, height: 25))
        XCTAssertEqual(DTB.CornerRadiusStyle.fixed(8).radii(), CGSize(width: 8, height: 8))
        XCTAssertEqual(DTB.CornerRadiusStyle.widthPercent(0.5).radii(), .zero)
        XCTAssertEqual(DTB.CornerRadiusStyle.heightPercent(0.5).radii(), .zero)
    }

    func testFontWeight() {
        XCTAssertEqual(UIFont.Weight.dtb("ultralight"), .ultraLight)
        XCTAssertEqual(UIFont.Weight.dtb("thin"), .thin)
        XCTAssertEqual(UIFont.Weight.dtb("light"), .light)
        XCTAssertEqual(UIFont.Weight.dtb("regular"), .regular)
        XCTAssertEqual(UIFont.Weight.dtb("medium"), .medium)
        XCTAssertEqual(UIFont.Weight.dtb("semibold"), .semibold)
        XCTAssertEqual(UIFont.Weight.dtb("bold"), .bold)
        XCTAssertEqual(UIFont.Weight.dtb("heavy"), .heavy)
        XCTAssertEqual(UIFont.Weight.dtb("black"), .black)
        XCTAssertEqual(UIFont.Weight.dtb(CGFloat(0.5)), UIFont.Weight(rawValue: 0.5))
        XCTAssertEqual(UIFont.Weight.dtb(Double(0.5)), UIFont.Weight(rawValue: 0.5))
        XCTAssertEqual(UIFont.Weight.dtb(Int(3)), UIFont.Weight(rawValue: 3))
        XCTAssertEqual(UIFont.Weight.dtb(NSNumber(value: 0.5)), UIFont.Weight(rawValue: 0.5))
        XCTAssertNil(UIFont.Weight.dtb("bogus"))
        XCTAssertNil(UIFont.Weight.dtb(nil))
    }

    func testFontWeightVariant() {
        XCTAssertEqual(UIFont.Weight.ultraLight.dtb.variant(), "UltraLight")
        XCTAssertEqual(UIFont.Weight.thin.dtb.variant(), "Thin")
        XCTAssertEqual(UIFont.Weight.light.dtb.variant(), "Light")
        XCTAssertEqual(UIFont.Weight.regular.dtb.variant(), "Regular")
        XCTAssertEqual(UIFont.Weight.medium.dtb.variant(), "Medium")
        XCTAssertEqual(UIFont.Weight.semibold.dtb.variant(), "Semibold")
        XCTAssertEqual(UIFont.Weight.bold.dtb.variant(), "Bold")
        XCTAssertEqual(UIFont.Weight.heavy.dtb.variant(), "Heavy")
        XCTAssertEqual(UIFont.Weight.black.dtb.variant(), "Black")
        XCTAssertEqual(UIFont.Weight(rawValue: 0.123).dtb.variant(), "0")
    }
}
