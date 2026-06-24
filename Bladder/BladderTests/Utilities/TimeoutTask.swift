//
//  TimeoutTask.swift
//  Bladder
//
//  Created by Sanny on 2026/5/28.
//
import Foundation

class TimeoutTask<Success> {
    /// 等待总时长
    let seconds: Int
    /// 异步任务
    let operation: @Sendable () async throws -> Success
    private var continuation: CheckedContinuation<Success, Error>? // 存储 value 内对 operation 的运行结果
    
    init(seconds: Int, operation: @Sendable @escaping () async throws -> Success) {
        self.seconds = seconds
        self.operation = operation
    }
    
    /// 实例属性，用于执行异步任务
    var value: Success {
        get async throws {
            // 成功 - 发出 Success 类型值；失败 - 抛出超时异常
            try await withCheckedThrowingContinuation { continuation in
                self.continuation = continuation // 存储运行结果
                
                // 先完成的可使用续体，较慢的会被取消
                // 超时异步任务：休眠后，续体仍未返回，则抛出异常
                Task {
                    try await Task.sleep(for: .seconds(seconds))
                    self.continuation?.resume(throwing: TimeoutError())
                    self.continuation = nil
                }
                
                // 指定异步任务：获取 operation 的返回值，通过续体返回
                Task {
                   let result = try await operation()
                    self.continuation?.resume(returning: result)
                    self.continuation = nil
                }
            }
        }
    }
    
    func cancel() {
        continuation?.resume(throwing: CancellationError())
        continuation = nil
    }
}

extension TimeoutTask {
    struct TimeoutError: LocalizedError {
        var errorDescription: String? {
            return "The operation timed out."
        }
    }
}
