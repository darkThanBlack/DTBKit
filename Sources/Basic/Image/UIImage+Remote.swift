//
//  UIImage+Remote.swift
//  DTBKit
//
//  Created by moonShadow on 2026/5/27
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//


import UIKit

extension DTB.StaticWrapper where T: UIImage {
    
    public func remote(_ value: Any?, completedHandler: ((Swift.Result<UIImage, Error>) -> ())? = nil) {
        if let p = DTB.Providers.get(DTB.Providers.remoteImageKey) {
            p.remote(value, completedHandler: completedHandler)
        }
    }
}
