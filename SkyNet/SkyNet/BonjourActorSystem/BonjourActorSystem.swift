//
//  BonjourActorSystem.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/17.
//

import Foundation
import Distributed
import os
import Combine
import UIKit

final class BonjourActorSystem: DistributedActorSystem, ObservableObject, @unchecked Sendable {
    // MARK: - Setup
    
    typealias ActorID = String
    typealias SerializationRequirement = Codable
    
    typealias InvocationEncoder = BonjourInvocationEncoder
    typealias InvocationDecoder = BonjourInvocationDecoder
    typealias ResultHandler = BonjourResultHandler
    
    private let lock = OSAllocatedUnfairLock()
    private var actors: [String : any DistributedActor] = [:] {
        didSet {
            let newCounter = actors.count
            let names = actors.keys.filter { $0 != localName }
            Task { @MainActor in
                actorCount = newCounter
                connectedActors = names
            }
        }
    }
    private let decoder = JSONDecoder()
    
    let localName: String
    @Published var actorCount = 0
    @Published var connectedActors: [String] = [] // 除本机外，其他在线设备名
    
    // MARK: - Initialization
    
    var service: BonjourService!
    var localActor: ScanActor! // 本地
    
    init(localName: String) {
        self.localName = localName
        self.service = BonjourService(localName: UIDevice.current.name, actorySystem: self)
        
        self.localActor = ScanActor(nameValue: localName, actorSyStem: self)
        
        withActors {
            $0[localActor.id] = localActor // 安全新增本地 actor
        }
    }
    
    /// 远程执行任务时，查找第一个可用且有容量的 actor
    func firstAvailableActor() async throws -> ScanActor {
        while true {
            for nextID in withActors(\.keys) {
                guard let nextAcotr = try? ScanActor.resolve(id: nextID, using: self),
                      try await nextAcotr.count < 4 else {
                    continue
                }
                
                do {
                    try await nextAcotr.commit()
                    return nextAcotr
                } catch {}
            }
            
            // 开启新循环找目标actor，避免快速循环，等 100ms
            try await Task.sleep(for: .milliseconds(100))
        }
        fatalError("Will Never Execute!")
    }
    
    func resolve<Act>(id: String, as actorType: Act.Type) throws -> Act? where Act : DistributedActor, String == Act.ID {
        return withActors { $0[id] as? Act }
    }
    
    func assignID<Act>(_ actorType: Act.Type) -> String where Act : DistributedActor, String == Act.ID {
        service.localSystemName // 远程设备名作唯一标识符（== displayName）
    }
    
    func resignID(_ id: String) {
        withActors { $0.removeValue(forKey: id) }
    }
    
    func actorReady<Act>(_ actor: Act) where Act : DistributedActor, String == Act.ID {
        withActors { $0[actor.id] = actor }
    }
    
    @discardableResult
    func withActors<Result>(_ block: (inout [String : any DistributedActor]) -> Result) -> Result {
        return lock.withLock {
            block(&actors)
        }
    }
    
    // MARK: Remote calls
    func makeInvocationEncoder() -> BonjourInvocationEncoder {
        BonjourInvocationEncoder()
    }
    
    func remoteCall<Act, Err, Res>(
        on recipientActor: Act,
        target: RemoteCallTarget,
        invocation: inout BonjourInvocationEncoder,
        throwing: Err.Type,
        returning: Res.Type
    ) async throws -> Res where Act : DistributedActor,
                                    Err : Error,
                                    String == Act.ID,
                                    Res: SerializationRequirement {
        var invocation = invocation
        invocation.setCallSignature(target.identifier)
        
        let response = try await service.send(invocation: invocation, to: recipientActor.id)
        guard let result = response.result else {
            throw BonjourError.resultNotFound
        }
        return try JSONDecoder().decode(Res.self, from: result)
    }
    
    func remoteCallVoid<Act, Err>(
        on recipientActor: Act,
        target: RemoteCallTarget,
        invocation: inout BonjourInvocationEncoder,
        throwing: Err.Type
    ) async throws where Act : DistributedActor, Err : Error, String == Act.ID {
        var invocation = invocation
        invocation.setCallSignature(target.identifier)
        
        _ = try await service.send(invocation: invocation, to: recipientActor.id)
    }
}

extension BonjourActorSystem {
    func didReceiveInvocation(_ invocationMessage: InvocationMessage, data: Data, from sender: String) {
        guard let recipient = withActors({ $0[localName] }) else {
            return
        }
        
        Task {
            let target = RemoteCallTarget(invocationMessage.callSignature)
            var invocationDecoder = BonjourInvocationDecoder(data: data)
            let resultHandler = ResultHandler()
            
            do {
                try await executeDistributedTarget(on: recipient,
                                                   target: target,
                                                   invocationDecoder: &invocationDecoder,
                                                   handler: resultHandler)
                
                let responseData = try await resultHandler.result?.get()
                let response = TaskResponse(result: responseData, id: invocationMessage.id)
                try self.service.send(response: response, to: sender)
            } catch {
                // 让调用超时，sender 会重试
                print(error)
            }
        }
    }
    
    func connectivityChangedFor(deviceName name: String, to connected: Bool) {
        print("Connectivity: \(name) \(connected)")
        
        if connected { // 添加：设备已连接 + 已解析remote actor
            if let remoteActor = try? ScanActor
                .resolve(id: name, using: self) {
                withActors { $0[remoteActor.id] = remoteActor }
            }
        } else { // 删除 + 发布通知：设备已断开连接
            withActors { $0.removeValue(forKey: name) }
            NotificationCenter.default.post(name: .disconnected, object: name)
        }
    }
}
