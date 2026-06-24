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
    private var counter: Int = 0
    /// 任务组开启时间
    private var started = Date()
    /// 单个扫描任务的平均耗时
    @MainActor @Published var countPerSecond: Double = 0.0
    
    /// 剩余待扫描的任务数
    @MainActor @Published var scheduled: Int = 0
    /// 已完成任务数
    @MainActor @Published var completed: Int = 0
    /// 图片分区，待扫描总数
    @Published var total: Int
    
    init(total: Int, localName: String) {
        self.total = total
    }
    
    // MARK: 无异常
    func worker(number: Int) async -> String {
        await onScheduled()
        
        let scanTask = ScanTask(input: number)
        let result = await scanTask.run()
        
        await onCompleted()
        
        return result
    }
    
    func runAllTasks() async {
        started = Date()
        
        // 父任务优先级 .userInitiated
        // 3.67 per sec
        await withTaskGroup(of: String.self) { [unowned self] group in
            let batchSize = 4 // 最大并发数量
            
            for i in 0..<batchSize {
                group.addTask { [unowned self] in
                    await worker(number: i)
                }
            }
            
            // 迭代结果，有完成就添加新任务，保持最大并发数量为 4
            var index = batchSize
            
            for await result in group {
                print("Complted: \(result) Time: \(Date().timeIntervalSince(started))")
                
                if index < total {
                    group.addTask { [unowned self] in
                        await worker(number: index) // 并发：数据竞争
                    }
                    index += 1
                }
            }
        }
        
        // 恢复初始状态
        await MainActor.run {
            completed = 0
            countPerSecond = 0
            scheduled = 0
        }
    }
     
    
    // 手动管理 Task 模拟 withTaskGroup
    func runWorkersWithTasks(total: Int) async {
        let results = Mutex([String]()) // 互斥锁
        var tasks = [Task<Void, Never>]()
        
        for number in 0..<total {
            let task = Task {
                let res = await worker(number: number)
                results.withLock { array in // 自动加锁、解锁
                    array.append(res)
                }
            }
            
            tasks.append(task)
        }
        
        // 等待所有任务执行完成
        for task in tasks {
            await task.value
        }
        
        print("扫描结果：\(results.withLock { $0 }.description)")
    }
    
    
    // MARK: 有异常
    // 返回值 Result<Success, Failure>，以及时在 TaskGroup 捕获异常，避免中断
    // 更多有TaskGroup 子任务使用 元组，可选值，group.next() 等处理
    func workerWithError(number: Int) async -> Result<String, Error> {
        await onScheduled()
        
        let scanTask = ScanTask(input: number)
        let result: Result<String, Error>
        do {
            result = try .success(await scanTask.runWithError())
        } catch {
            result = .failure(error)
        }
        
        await onCompleted()
        
        return result
    }
    
    func runAllTasksWithError() async throws {
        started = Date()
        
        try await withThrowingTaskGroup(of: Result<String, Error>.self) { [unowned self] group in
            let batchSize = 4
            
            for i in 0..<batchSize {
                group.addTask { [unowned self] in
                    await workerWithError(number: i)
                }
            }
            
            var index = batchSize
            for try await result in group {
                switch result {
                case .success(let num):
                    print("Completed: \(num)")
                case .failure(let error):
                    print("Failed: \(error.localizedDescription)")
                }
                
                if index < total {
                    group.addTask { [unowned self] in
                        await workerWithError(number: index)
                    }
                    index += 1
                }
            }
        }
        
        // 恢复初始状态
        await MainActor.run {
            completed = 0
            countPerSecond = 0
            scheduled = 0
            counter = 0
        }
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
        counter += 1
        scheduled -= 1
        
        countPerSecond = Double(counter) / Date().timeIntervalSince(started)
    }
}
/*
 不限制最大并发数
 func runAllTasks() async {
     started = Date()
     
     // 父任务优先级 .userInitiated
     // 6.62 per sec
     let scans =
     await withTaskGroup(of: String.self) { [unowned self] group -> [String] in
         for index in 0..<total {
             group.addTask { [unowned self] in
                 await worker(number: index) // 并发
             }
         }
         
         return await group.reduce(into: [String]()) { result, nextStr in
             result.append(nextStr)
         }
     }
     print("Complted: \(scans.description)")
     
     // 恢复初始状态
     await MainActor.run {
         completed = 0
         countPerSecond = 0
         scheduled = 0
     }
 }
 */
