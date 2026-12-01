//
//  ThemeProviderTests.swift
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

final class ThemeProviderTests: XCTestCase {

    private var temporaryBundle: Bundle?

    override func tearDown() {
        if let temporaryBundle = temporaryBundle {
            removeThemeTestBundle(temporaryBundle)
        }
        temporaryBundle = nil
        DTB.ThemeManager.shared.setup(bundles: [.main])
        super.tearDown()
    }

    func testColorProviderParsing() throws {
        let bundle = try makeThemeTestBundle([
            "colors.json": ##"{"dtb.bg":"FFFFFF","dtb.text":{"light":"111111","dark":"222222"},"dtb.onlyLight":{"light":"333333"}}"##
        ])
        temporaryBundle = bundle
        DTB.ThemeManager.shared.setup(bundles: [bundle])

        let provider = DTB.DefaultColorProvider()
        provider.reload(mode: .light)
        XCTAssertEqual(provider.mapper["dtb.bg"]?["light"], UIColor.dtb.hex("FFFFFF"))
        XCTAssertNotNil(provider.mapper["dtb.bg"]?["dark"])
        XCTAssertEqual(provider.create("dtb.text"), UIColor.dtb.hex("111111"))
        XCTAssertNil(provider.create("dtb.missing"))

        provider.reload(mode: .dark)
        XCTAssertEqual(provider.create("dtb.text"), UIColor.dtb.hex("222222"))
        XCTAssertEqual(provider.create("dtb.onlyLight"), provider.mapper["dtb.onlyLight"]?["dark"])
        XCTAssertEqual(provider.create("#FF0000"), UIColor.red)
    }

    func testI18NProviderParsing() throws {
        let bundle = try makeThemeTestBundle([
            "string_zh.json": ##"{"dtb.a":"中文","dtb.b":"甲"}"##,
            "string_en.json": ##"{"dtb.a":"English"}"##
        ])
        temporaryBundle = bundle
        DTB.ThemeManager.shared.setup(bundles: [bundle])

        let provider = DTB.DefaultI18NProvider()
        provider.reload(language: .zh)
        XCTAssertEqual(provider.mapper["dtb.a"]?["zh"], "中文")
        XCTAssertEqual(provider.mapper["dtb.a"]?["en"], "English")
        XCTAssertEqual(provider.query("dtb.a"), "中文")
        XCTAssertEqual(provider.query(format: "dtb.a"), "中文")
        XCTAssertEqual(provider.create("dtb.a"), "中文")

        provider.reload(language: .en)
        XCTAssertEqual(provider.query("dtb.a"), "English")
        XCTAssertEqual(provider.query("dtb.b"), "dtb.b")
    }

    func testStylesProviderParsing() throws {
        let bundle = try makeThemeTestBundle([
            "shape_style.json": ##"{"dtb.box":{"corners":["topLeft"],"radius":12,"lineWidth":1}}"##,
            "gradient_style.json": ##"{"dtb.gradient":{"colors":["#FF0000","#00FF00"],"type":"axial"}}"##,
            "container_style.json": ##"{"dtb.card":{"backgroundColor":"#FFFFFF","shape":"dtb.box"}}"##
        ])
        temporaryBundle = bundle
        DTB.ThemeManager.shared.setup(bundles: [bundle])

        let provider = DTB.DefaultStylesProvider()
        provider.reload()

        let shape = provider.mapper["shape_style"]?["dtb.box"] as? DTB.ShapeStyle
        XCTAssertEqual(shape?.radius, .fixed(12))
        XCTAssertEqual(shape?.corners, .topLeft)

        let gradient = provider.mapper["gradient_style"]?["dtb.gradient"] as? DTB.GradientStyle
        XCTAssertEqual(gradient?.colors?.count, 2)

        let container = provider.mapper["container_style"]?["dtb.card"] as? DTB.ContainerStyle
        XCTAssertEqual(container?.shape?.radius, .fixed(12))
        XCTAssertEqual(container?.shape?.fillColor, UIColor.dtb.hex("FFFFFF"))
    }

    func testStylesProviderFormats() throws {
        let bundle = try makeThemeTestBundle([
            "shape_style.json": ##"{"dtb.s2":{"fillRule":"evenOdd","lineCap":"square","lineJoin":"bevel","lineDashPattern":[1,2],"strokeStart":0.1,"strokeEnd":0.9,"miterLimit":5,"lineDashPhase":2}}"##,
            "gradient_style.json": ##"{"dtb.g2":{"colors":["#FF0000"],"locations":[0,1],"startPoint":{"x":0,"y":0.5},"endPoint":{"x":1,"y":0.5},"type":"radial"}}"##,
            "container_style.json": ##"{"dtb.c2":{"margin":{"top":1,"left":2,"bottom":3,"right":4},"padding":{"top":5,"left":6,"bottom":7,"right":8},"shape":"dtb.s2","gradient":"dtb.g2"}}"##,
            "text_style.json": ##"{"dtb.text":{"font":{"size":15,"weight":"medium"},"textColor":"#FF0000"}}"##,
            "button_style.json": ##"{"dtb.button":{"title":"OK","backgroundColor":"#FFFFFF","padding":{"top":1,"left":2,"bottom":3,"right":4},"imageSize":{"width":10,"height":20},"imageDirection":"left","imageOffset":{"dx":1,"dy":2},"tintColor":"#00FF00","font":{"size":13,"weight":"regular"},"textColor":"#000000"}}"##,
            "label_style.json": ##"{"dtb.label":{"padding":{"top":1,"left":2,"bottom":3,"right":4},"numberOfLines":2,"textAlignment":"center","backgroundColor":"#FFFFFF","font":{"size":12,"weight":"regular"},"textColor":"#000000","shape":{"radius":4}}}"##
        ])
        temporaryBundle = bundle
        DTB.ThemeManager.shared.setup(bundles: [bundle])

        let provider = DTB.DefaultStylesProvider()
        provider.reload()

        let shape = provider.mapper["shape_style"]?["dtb.s2"] as? DTB.ShapeStyle
        XCTAssertEqual(shape?.fillRule, .evenOdd)
        XCTAssertEqual(shape?.lineCap, .square)
        XCTAssertEqual(shape?.lineJoin, .bevel)
        XCTAssertEqual(shape?.lineDashPattern, [1, 2])
        XCTAssertEqual(shape?.strokeStart, 0.1)
        XCTAssertEqual(shape?.miterLimit, 5)
        XCTAssertEqual(shape?.lineDashPhase, 2)

        let gradient = provider.mapper["gradient_style"]?["dtb.g2"] as? DTB.GradientStyle
        XCTAssertEqual(gradient?.type, .radial)
        XCTAssertEqual(gradient?.locations, [0, 1])
        XCTAssertEqual(gradient?.startPoint, CGPoint(x: 0, y: 0.5))
        XCTAssertEqual(gradient?.endPoint, CGPoint(x: 1, y: 0.5))

        let container = provider.mapper["container_style"]?["dtb.c2"] as? DTB.ContainerStyle
        XCTAssertEqual(container?.margin, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4))
        XCTAssertEqual(container?.padding, UIEdgeInsets(top: 5, left: 6, bottom: 7, right: 8))
        XCTAssertNotNil(container?.shape)
        XCTAssertNotNil(container?.gradient)
        XCTAssertNotNil(container?.gradient?.shapeMask)

        let text = provider.mapper["text_style"]?["dtb.text"] as? DTB.TextStyle
        XCTAssertNotNil(text?.font)
        XCTAssertEqual(text?.textColor, UIColor.dtb.hex("FF0000"))

        let button = provider.mapper["button_style"]?["dtb.button"] as? DTB.ButtonStyle
        XCTAssertEqual(button?.title, "OK")
        XCTAssertEqual(button?.contentEdgeInsets, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4))
        XCTAssertEqual(button?.imageSize, CGSize(width: 10, height: 20))
        XCTAssertEqual(button?.imageDirection, .left)
        XCTAssertEqual(button?.imageOffset, CGVector(dx: 1, dy: 2))
        XCTAssertNotNil(button?.tintColor)

        let label = provider.mapper["label_style"]?["dtb.label"] as? DTB.LabelStyle
        XCTAssertEqual(label?.contentEdgeInsets, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4))
        XCTAssertEqual(label?.numberOfLines, 2)
        XCTAssertEqual(label?.textAlignment, .center)
        XCTAssertEqual(label?.shape?.radius, .fixed(4))
        XCTAssertEqual(label?.shape?.fillColor, UIColor.dtb.hex("FFFFFF"))
        XCTAssertNotNil(label?.font)
        XCTAssertEqual(label?.textColor, UIColor.dtb.hex("000000"))

        let instance = DTB.ShapeStyle(corners: .topLeft, radius: .fixed(4))
        XCTAssertEqual(DTB.ShapeStyle.style(instance), instance)
        XCTAssertNotNil(DTB.ShapeStyle.style("dtb.s2"))
        XCTAssertNil(DTB.ShapeStyle.style(nil))
        XCTAssertNil(DTB.ShapeStyle.style(123))
        XCTAssertNil(provider.createShapeStyle(123))
        XCTAssertNotNil(provider.createShapeStyle("dtb.s2"))
        XCTAssertNil(provider.createShapeStyle("missing"))
        XCTAssertNil(provider.createGradientStyle("missing"))
        XCTAssertNil(provider.createTextStyle(123))
        XCTAssertNil(provider.createContainerStyle("missing"))
        XCTAssertNil(provider.createButtonStyle(123))
        XCTAssertNil(provider.createLabelStyle("missing"))
    }

    func testStylesProviderInvalidJSON() throws {
        let bundle = try makeThemeTestBundle(["shape_style.json": "{invalid"])
        temporaryBundle = bundle
        DTB.ThemeManager.shared.setup(bundles: [bundle])

        let provider = DTB.DefaultStylesProvider()
        provider.reload()
        XCTAssertTrue(provider.mapper["shape_style"]?.isEmpty ?? true)
    }

    func testFontProviderBranches() throws {
        let bundle = try makeThemeTestBundle(["broken.ttf": Data([0x00, 0x01, 0x02, 0x03])])
        temporaryBundle = bundle
        DTB.ThemeManager.shared.setup(bundles: [bundle])

        let provider = DTB.DefaultFontProvider()
        provider.reload()
        XCTAssertTrue(provider.customFontNames.isEmpty)
        XCTAssertNotNil(provider.create(["size": 15.0, "weight": "medium"]))
        XCTAssertNotNil(provider.create(15.0))
        XCTAssertNil(provider.create("not a font"))
    }

    func testLocalImageProvider() throws {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2))
        let image = renderer.image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        }
        guard let data = image.pngData() else {
            return XCTFail("pngData is nil")
        }
        let bundle = try makeThemeTestBundle([
            "icon.png": data,
            "photo.jpg": image.jpegData(compressionQuality: 1.0) ?? Data()
        ])
        temporaryBundle = bundle
        DTB.ThemeManager.shared.setup(bundles: [bundle])

        let provider = DTB.DefaultLocalImageProvider()
        XCTAssertNotNil(provider.create("icon", bundle: bundle))
        XCTAssertNotNil(provider.create(bundle.bundleURL.appendingPathComponent("icon.png"), bundle: nil))
        XCTAssertNotNil(provider.create(bundle.bundleURL.appendingPathComponent("icon.png").path, bundle: nil))
        XCTAssertNotNil(provider.create("icon", bundle: nil))
        XCTAssertNotNil(provider.create("photo", bundle: bundle))
        if #available(iOS 13.0, *) {
            XCTAssertNotNil(provider.create("chevron.right", bundle: nil))
        }
        XCTAssertNil(provider.create(nil, bundle: nil))
        XCTAssertNil(provider.create(123, bundle: nil))
    }

    func testThemeManagerSetupAndSnapshot() throws {
        let bundle = try makeThemeTestBundle([
            "colors.json": ##"{"dtb.bg":"FFFFFF"}"##,
            "string_zh.json": ##"{"dtb.a":"中文"}"##,
            "shape_style.json": ##"{"dtb.box":{"radius":8}}"##
        ])
        temporaryBundle = bundle
        DTB.ThemeManager.shared.setup(bundles: [bundle])

        let snapshot = DTB.ThemeManager.shared.debugSnapshot
        XCTAssertFalse(snapshot.colors.isEmpty)
        XCTAssertFalse(snapshot.strings.isEmpty)
        XCTAssertFalse(snapshot.styles.isEmpty)
        XCTAssertEqual(DTB.ThemeManager.shared.bundles.first?.bundleURL, bundle.bundleURL)
    }

    func testThemeManagerUpdates() {
        let original = DTB.ThemeManager.shared.context
        defer { DTB.ThemeManager.shared.updateContext(original) }

        DTB.ThemeManager.shared.update(colorMode: .dark)
        XCTAssertEqual(DTB.ThemeManager.shared.context.colorMode, .dark)

        DTB.ThemeManager.shared.update(language: .zh)
        XCTAssertEqual(DTB.ThemeManager.shared.context.language, .zh)
    }
}
