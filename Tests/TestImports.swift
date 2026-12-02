//
//  TestImports.swift
//  DTBKit
//
//  Created by moonShadow on 2026/12/01
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//

import XCTest

#if canImport(DTBKit)
@testable @_exported import DTBKit
#else
@testable @_exported import DTBKit_Core
@testable @_exported import DTBKit_Basic
@testable @_exported import DTBKit_Theme
#endif
