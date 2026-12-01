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

    func testFontWeightCreate() {
        XCTAssertEqual(UIFont.Weight.dtb.create("ultralight"), .ultraLight)
        XCTAssertEqual(UIFont.Weight.dtb.create("thin"), .thin)
        XCTAssertEqual(UIFont.Weight.dtb.create("light"), .light)
        XCTAssertEqual(UIFont.Weight.dtb.create("regular"), .regular)
        XCTAssertEqual(UIFont.Weight.dtb.create("medium"), .medium)
        XCTAssertEqual(UIFont.Weight.dtb.create("semibold"), .semibold)
        XCTAssertEqual(UIFont.Weight.dtb.create("bold"), .bold)
        XCTAssertEqual(UIFont.Weight.dtb.create("heavy"), .heavy)
        XCTAssertEqual(UIFont.Weight.dtb.create("black"), .black)
        XCTAssertEqual(UIFont.Weight.dtb.create(CGFloat(0.5)), UIFont.Weight(rawValue: 0.5))
        XCTAssertNil(UIFont.Weight.dtb.create("bogus"))
        XCTAssertNil(UIFont.Weight.dtb.create(nil))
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
