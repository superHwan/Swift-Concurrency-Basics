//
//  AsyncStream+Extensions.swift
//  Bladder
//
//  Created by Sanny on 2026/5/19.
//

extension AsyncStream {
    /// 简化 for-await-in 的使用：异步序列元素执行 body 闭包的操作
    func forEach(body: (Element) -> Void) async throws {
        for try await element in self {
            body(element)
        }
    }
}
/*
 for try await message in counter {
     try await say(message)
 }
 
 try await counter.forEach {
     try await say($0)
 }
 */
