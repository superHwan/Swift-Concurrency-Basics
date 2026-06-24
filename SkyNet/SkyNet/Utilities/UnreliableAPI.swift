//
//  UnreliableAPI.swift
//  Sky
//
//  Created by Sanny on 2026/6/11.
//
// 由于 TaskGroup 内并发调用大量UnreliableAPI，必须提供单例，以让所有调用方进入同一串行队列，保护 counter
import Foundation

/// 模拟偶发错误
actor UnreliableAPI {
    static let shared = UnreliableAPI() // 让所有调用进入同一串行队列
    
    var counter = 0
    
    struct Error: LocalizedError {
        var errorDescription: String? {
            return "UnreliableAPI.action(failingEvery:) failed."
        }
    }
    
    /// 指定次数下抛出异常
    /// - Parameter failingEvery: 第几次抛错
    func action(failingEvery: Int) throws {
        counter += 1
        
        if counter % failingEvery == 0 {
            counter = 0
            throw Error()
        }
    }
}
