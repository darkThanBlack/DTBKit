//
//  DTBKit.swift
//  DTBKit
//
//  Created by moonShadow on 2023/6/28
//  Copyright © 2023 darkThanBlack. All rights reserved.
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//

import UIKit

@_exported import SnapKit

#if canImport(Toast)
@_exported import Toast
#elseif canImport(Toast_Swift)
@_exported import Toast_Swift
#endif

#if canImport(DTBKit_Basic)
@_exported import DTBKit_Basic
#endif

#if canImport(DTBKit_Theme)
@_exported import DTBKit_Theme
#endif


extension DTB.Notifications {
    
    public static let appNeedRestart = NSNotification.Name("kDTBKitAppNeedRestartKey")
}

extension DTB {
    
    /// UIKit constraints
    public static let layout = LayoutManager.shared
}
