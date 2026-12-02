//
//  AppManager.swift
//  DTBKit
//
//  Created by moonShadow on 2024/1/11
//
//
//  LICENSE: SAME AS REPOSITORY
//  Contact me: [GitHub](https://github.com/darkThanBlack)
//


import Foundation

extension DTB {
    
    /// Memory dict / App data / etc.
    public final class AppManager {
        
        public static let shared = AppManager()
        private init() {}
        
        private var memory: [String: Any] = [:]
        
        private var weakMemory: [String: DTB.Weaker<AnyObject>] = [:]
        
        private let mLock = NSLock()
        
        private let wLock = NSLock()
        
        /// Read data from a dictionary owned by a singleton.
        ///
        /// 从单例持有的字典中读取数据。
        @inline(__always)
        public func get<Value>(_ key: DTB.ConstKey<Value>) -> Value? {
            mLock.lock()
            defer { mLock.unlock() }
            return memory[key.key_] as? Value
        }
        
        /// Write data to a dictionary owned by a singleton.
        ///
        /// 向单例持有的字典中写入数据，传 nil 表示移除。
        @inline(__always)
        public func set<Value>(_ value: Value?, key: DTB.ConstKey<Value>) {
            mLock.lock()
            defer { mLock.unlock() }
            memory[key.key_] = value
        }
        
        /// Read weak wrapped data from a dictionary owned by a singleton.
        ///
        /// 从单例持有的字典中读取弱引用对象，对象已释放时顺手清掉该 key。
        @inline(__always)
        public func getWeak<Value: AnyObject>(_ key: DTB.ConstKey<Value>) -> Value? {
            wLock.lock()
            defer { wLock.unlock() }
            if let result = weakMemory[key.key_]?.value as? Value {
                return result
            } else {
                weakMemory[key.key_] = nil
                return nil
            }
        }
        
        /// Write weak wrapped data to a dictionary owned by a singleton.
        ///
        /// 向单例持有的字典中写入弱引用对象。
        @inline(__always)
        public func setWeak<Value: AnyObject>(_ value: Value?, key: DTB.ConstKey<Value>) {
            wLock.lock()
            defer { wLock.unlock() }
            weakMemory[key.key_] = DTB.Weaker(value)
        }
    }
}
