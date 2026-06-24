//
//  NotificationCenter+Extensions.swift
//  Bladder
//
//  Created by Sanny on 2026/5/19.
//

import Foundation

extension NotificationCenter {
    // 监听指定通知中心（调用该方法的对象），并将通知以异步序列的形式发送
    func notifications(for name: Notification.Name) -> AsyncStream<Notification> {
        AsyncStream { continuation in
            let observer = self.addObserver(forName: name, object: nil, queue: nil) { notification in
                continuation.yield(notification)
            }
            
            // 序列结束/取消时，自动移除监听，防止内存泄漏
            continuation.onTermination = { [weak self] _ in
                self?.removeObserver(observer)
            }
        }
    }
}
