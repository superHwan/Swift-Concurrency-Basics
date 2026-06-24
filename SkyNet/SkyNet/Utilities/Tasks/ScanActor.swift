//
//  ScanActor.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/19.
//

import Foundation
import Distributed

distributed actor ScanActor {
    typealias ActorSystem = BonjourActorSystem
    
    private let nameValue: String // 唯一标识符
    private var countValue: Int = 0 // 待完成任务数
    
    init(nameValue: String, actorSyStem: ActorSystem) {
        self.nameValue = nameValue
        self.actorSystem = actorSyStem
    }
    
    // MARK: remote properties
    distributed var name: String {
        nameValue
    }
    distributed var count: Int {
        countValue
    }
    
    // MARK: remote methods
    /// 新增待执行任务
    distributed func commit() {
        countValue += 1
        
        // 通知
        NotificationCenter.default.post(name: .localTaskUpdate,
                                        object: nil,
                                        userInfo: [Notification.taskStatusKey : "Commit"])
    }
    
    /// 接收并执行任务，类似本地运行任务
    distributed func run(_ task: ScanTask) async throws -> Data {
        var info: [String : Any] = [:] // 与运行状态相符的通知
        
        defer {
            countValue -= 1
            NotificationCenter.default.post(name: .localTaskUpdate,
                                            object: nil,
                                            userInfo: info)
        }
        
        // 任务完成时，发送通知
        do {
            let data = try await task.runWithError()
            info[Notification.taskStatusKey] = "Task \(task.input) Completed."
            return data
        } catch {
            info[Notification.taskStatusKey] = "Task \(task.input) Failed."
            throw error
        }
        
    }
}
