//
//  SkyViewModel.swift
//  Sky
//
//  Created by Sanny on 2026/6/9.
//
import Combine
import Foundation
import Synchronization

class SkyViewModel: ObservableObject {
    /// 计数器，完成任务数
    private var counted: Int = 0
    /// 任务组开启时间
    private var started = Date()
    /// 单个扫描任务的平均耗时
    @MainActor @Published var countPerSecond: Double = 0.0
    
    @MainActor @Published var isConnected = false
    @MainActor @Published var isCollaborating = false
    /// 剩余待扫描的任务数
    @MainActor @Published var scheduled: Int = 0 {
        didSet {
            Task {
                isCollaborating = scheduled > 0 && actorSystem.actorCount > 1
            }
        }
    }
    /// 已完成任务数
    @MainActor @Published var completed: Int = 0
    /// 图片分区，待扫描总数
    @Published var total: Int
    
    @MainActor @Published var localTasksCompleted: [String] = []
    
    let actorSystem: BonjourActorSystem
    
    init(total: Int, localName: String) {
        self.total = total
        self.actorSystem = BonjourActorSystem(localName: localName)
        systemConnectivityHandler()
    }
    
    func systemConnectivityHandler() {
        Task {
            for await count in actorSystem.$actorCount.values {
                Task { @MainActor in
                    isConnected = count > 1
                }
            }
        }
        
        // 异步监听 .localTaskUpdate 通知
        Task {
            for await notification in NotificationCenter.default.notifications(named: .localTaskUpdate) {
                let status = notification.taskStatus
                let runningTasksStatus = try await actorSystem.localActor.count
                
                // 校验 本地无排队任务 + Actor 仍在跑任务，则为远程推送的任务，追加状态记录
                Task { @MainActor in
                    if scheduled == 0 {
                        isCollaborating = runningTasksStatus > 0
                    }
                    localTasksCompleted.append(status)
                }
            }
        }
    }
    
    // MARK: 有异常
    // 返回值 Result<Success, Failure>，以及时在 TaskGroup 捕获异常，避免中断
    // 更多有TaskGroup 子任务使用 元组，可选值，group.next() 等处理
    func workerWithError(number: Int, actor: ScanActor) async -> Result<Data, ScanTaskError> {
        await onScheduled()
        
        let scanTask = ScanTask(input: number)
        let result: Result<Data, ScanTaskError>
        do {
            result = try .success(await actor.run(scanTask))
        } catch {
            result = .failure(.init(underlyingError: error, task: scanTask))
        }
        
        await onCompleted()
        
        return result
    }
    
    func runAllTasksWithError() async throws {
        started = Date()
        
        try await withThrowingTaskGroup(of: Result<Data, ScanTaskError>.self) { [unowned self] group in
            for index in 0..<total {
                let actor = try await actorSystem.firstAvailableActor() // 第一个可用的actor
                
                group.addTask { [unowned self] in
                    await workerWithError(number: index, actor: actor)
                }
            }
            
            
            for try await result in group {
                switch result {
                case .success(let num):
                    print("Completed: \(num)")
                case .failure(let error):
                    // 重试异常任务
                    group.addTask(priority: .high) {
                        print("Re-run task: \(error.task.input)")
                        print("Failed with: \(error.underlyingError)")
                        return await self.workerWithError(number: error.task.input, actor: self.actorSystem.localActor)
                    }
                }
            }
        }
        
        // 恢复初始状态
        await MainActor.run {
            completed = 0
            countPerSecond = 0
            scheduled = 0
            counted = 0
        }
        print("Done")
    }
    
    // MARK: 更新与 UI 相关的值
    /// 新增到线程中等待执行的任务
    @MainActor
    private func onScheduled() {
        scheduled += 1
    }
    
    /// 单个任务执行完后，更新与 UI 相关的值
    @MainActor
    private func onCompleted() {
        completed += 1
        counted += 1
        scheduled -= 1
        
        countPerSecond = Double(counted) / Date().timeIntervalSince(started)
    }
}

extension SkyViewModel {
    // 出现异常时，持有对应的异常任务
    struct ScanTaskError: Error {
        let underlyingError: Error
        let task: ScanTask
    }
}
