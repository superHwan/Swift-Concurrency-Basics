//
//  ScanTask.swift
//  Sky
//
//  Created by Sanny on 2026/6/11.
//
// 扫描操作
import Foundation

struct ScanTask: Identifiable {
    let id = UUID()
    let input: Int
    
    /// 线程阻塞 1s，模拟扫描任务
    func run() async -> String {
        await Task(priority: .medium) {
//            printCurrentThread(tag: "Task 内")
            await withCheckedContinuation { continuation in
                Thread.sleep(forTimeInterval: 1)
                continuation.resume()
            }
        }.value
        return "\(input)"
    }
    
    /// 线程阻塞 1s，模拟扫描任务，且每 10 个任务抛一次异常
    func runWithError() async throws -> String {
        try await UnreliableAPI.shared.action(failingEvery: 10)
        
        // 线程阻塞 1s（Task.sleep 只阻塞任务，线程仍可用）
        // await Task.value 有挂起点，恢复才能向后执行；Task 直接向后执行，无阻塞作用
        await Task(priority: .medium) {
            await withCheckedContinuation { continuation in
                Thread.sleep(forTimeInterval: 1)
                continuation.resume()
            }
        }.value
        
        return "\(input)"
    }
}
