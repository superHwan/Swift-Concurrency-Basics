//
//  BonjourService.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/17.
//

import Foundation
import Network
import Distributed

extension Notification.Name {
    static let response = Notification.Name("response")
    static let disconnected = Notification.Name("disconnect")
}

final class BonjourService {
    // Bonjour 服务类型，标准格式 _name._tcp
    private let serviceType = "_skynet_nw._tcp"
    // 本地设备标识
    let localSystemName: String
    
    // Network 核心
    private let nwQueue = DispatchQueue(label: "com.skynet.bonjour.nwqueue")
    private var listener: NWListener?
    private var browser: NWBrowser?
    private var previousFoundNames: [String] = [] // 上一轮连接的所有远程设备名
    // 连接池：key - 远程设备名，value - TCP 连接
    private var connections: [String : NWConnection] = [:]
    
    weak var actorySystem: BonjourActorSystem?
    
    init(localName: String, actorySystem: BonjourActorSystem) {
        self.actorySystem = actorySystem
        
        // 1. 持久化本地设备名（替代 MCPeerID 归档逻辑）
        if let savedName = UserDefaults.standard.string(forKey: NetworkServiceConstants.localDeviceNameStorageKey) {
            localSystemName = savedName
        } else {
            // 首次存储，使用传入名，永久复用
            self.localSystemName = localName.trimmingCharacters(in: .whitespacesAndNewlines)
            UserDefaults.standard.set(self.localSystemName, forKey: NetworkServiceConstants.localDeviceNameStorageKey)
        }
        
        // 2. 启动广播本机 Bonjour 服务 + 扫描局域网设备
        startAdvertiseLocalService()
        startBrowseRemoteService()
    }
    
    func send(invocation: BonjourInvocationEncoder, to recipient: String) async throws -> TaskResponse {
        guard let targetConnection = connections[recipient] else {
            throw BonjourError.peerDisconnected(name: recipient)
        }
        let payload = try invocation.data
        
        // 发送可靠 TCP 数据
        try await sendRawData(payload, on: targetConnection)
        
        // 5s 超时等待响应
        let networkRequest = TimeoutTask(seconds: 5) {
            for await notification in NotificationCenter.default.notifications(named: .response) {
                guard let response = notification.object as? TaskResponse,
                      response.id == invocation.message.id else {
                    continue
                }
                return response
            }
            
            fatalError("Will Never Execute")
        }
        
        // 监听设备断开，取消等待任务
        Task {
            for await notification in NotificationCenter.default.notifications(named: .disconnected) {
                guard notification.object as? String == recipient else { continue }
                
                await networkRequest.cancel() // 
            }
        }
        
        return try await networkRequest.value
    }
    
    func send(response: TaskResponse, to peerName: String) throws {
        guard let targetConnection = connections[peerName] else {
            throw BonjourError.peerDisconnected(name: peerName)
        }
        let payload = try JSONEncoder().encode(response)
        
        // 同步封装，上层 try catch，内部异步发送
        sendRawDataFireAndForget(payload, on: targetConnection)
    }
    
    // MARK: - Bonjour 广播本机（替代 MCNearbyServiceAdvertiser）
    func startAdvertiseLocalService() {
        let params = NWParameters.tcp
        // 开启蓝牙/WiFi对等发现，等价 MPC 双链路
        params.includePeerToPeer = true
        
        do {
            
            let listener = try NWListener(using: params)
            
            //1. 构建 Bonjour 广播服务，指定广播名 = localSystemName
            let txtRecord = createTXTRecord(with: localSystemName)
            
            
            // 初始化 NWListener.Service: name=本机节点名，type=bonjour类型，附带TXT
            var bonjourService = NWListener.Service(name: localSystemName,
                                                    type: serviceType,
                                                    domain: "local.",
                                                    txtRecord: txtRecord)
            
//            bonjourService.noAutoRename = true // 禁止系统自动重名（重名不会加 (2) 后缀）
            listener.service = bonjourService
            
            // 监听 Bonjour 注册状态（名称冲突、注册成功/失败）
            listener.serviceRegistrationUpdateHandler = { update in
                switch update {
                case .add(let endpoint):
                    if case .service(let registeredName, _, _, _) = endpoint {
                        print("Bonjour registered as: \(registeredName)")
                    }
                case .remove(let _):
                    print("Bonjour service unregistered")
                @unknown default: break
                }
            }
            
            // 入站连接回调
            listener.newConnectionHandler = { [weak self] incomingConnection in
                self?.handleNewConnection(incomingConnection)
            }
            
            // listener 全局状态
            listener.stateUpdateHandler = { state in
                switch state {
                case .failed(let error):
                    print("Listener failed: \(error.localizedDescription)")
                default:
                    break
                }
            }
            
            listener.start(queue: nwQueue)
            self.listener = listener
        } catch {
            print("Create NWListener failed: \(error)")
        }
    }
    
    // MARK: - Bonjour 扫描远端设备（替代 MCNearbyServiceBrowser）
    func startBrowseRemoteService() {
        let params = NWParameters.tcp
        params.includePeerToPeer = true
        
        
        // 构建 Bonjour 扫描描述符
        let bonjourDesc = NWBrowser.Descriptor.bonjourWithTXTRecord(type: serviceType, domain: "local.")
        let browser = NWBrowser(for: bonjourDesc, using: params)
        
        browser.stateUpdateHandler = { state in
            if case .failed(let error) = state {
                print("Browser failed: \(error.localizedDescription)")
            }
        }
        
        // 发现新设备自动发起连接（原browser.invitePeer逻辑）- 扫描结果变更回调
        browser.browseResultsChangedHandler = { [weak self] results, _ in
            guard let self = self else { return }
            
            // 1. 提取当前本轮所有在线设备名
            let currentNames = results.compactMap { result -> String? in
                // 从扫描端点读取 TXT 记录中的业务设备名
                guard let txt = result.endpoint.txtRecord,
                      let remoteName = txt[NetworkServiceConstants.deviceIdentifier],
                      remoteName != self.localSystemName else {
                    return nil
                }
                return remoteName
            }
            
            // 2.找出本轮消失的设备（上一轮有，此轮无）
            let lostNames = self.previousFoundNames.filter { !currentNames.contains($0) }
            for lostName in lostNames {
                actorySystem?.connectivityChangedFor(deviceName: lostName, to: false)
            }
            
            // 3. 遍历当前在线设备，新设备发起连接
            for result in results {
                // 从扫描端点读取 TXT 记录中的业务设备名
                // 可单独写成一组 guard
                guard case .bonjour(let txtRecord) = result.metadata else {
                    print("❌ 无 TXT 元数据")
                    continue
                }
                guard let remoteName = txtRecord[NetworkServiceConstants.deviceIdentifier] else {
                    print("❌ TXT 缺乏 device-identifier 键")
                    continue
                }
                if remoteName == self.localSystemName {
                    print("与本机同名，跳过")
                    continue
                }
                if self.connections[remoteName] != nil {
                    print("已存在连接，跳过")
                    continue
                }
                print("✅ 成功读取远端name：\(remoteName), 本机name：\(self.localSystemName)")
                // 已有连接直接跳过，不重复创建
                guard self.connections[remoteName] == nil else {
                    print("设备\(remoteName) 已存在连接，跳过新建")
                    continue
                }
                // 根据扫描到的 result.endpoint（Bonjour 服务） 创建 TCP 连接
                let conn = NWConnection(to: result.endpoint, using: params)
                self.handleNewConnection(conn)
                conn.start(queue: self.nwQueue)
            }
            
            // 4. 更新，用于下一轮判断离线设备
            previousFoundNames = currentNames
        }
        
        browser.start(queue: nwQueue)
        self.browser = browser
    }
    
    // MARK: - 底层发送封装
    /// 异步等待发送完成（send invocation 使用）
    private func sendRawData(_ data: Data, on connection: NWConnection) async throws {
        // send 无返回值，用常量显式接收返回值
        let _: Void  = try await withCheckedThrowingContinuation { continuation in
            connection.send(content: data, completion: .contentProcessed({ error in
                if let error {
                    continuation.resume(throwing: BonjourError.networkFailed(underlying: error))
                } else {
                    continuation.resume()
                }
            }))
        }
    }
    
    // 同步触发发送，不等待（send response 用）
    private func sendRawDataFireAndForget(_ data: Data, on connection: NWConnection) {
        connection.send(content: data, completion: .contentProcessed({ error in
            if let error {
                print("Send response failed: \(error.localizedDescription)")
            }
        }))
    }
    
    // MARK: - 连接统一管理（替代 MCSessionDelegate）
    /// 统一处理新 TCP 连接（入站/出站共用），启动持续接收循环 receiveLoop
    private func handleNewConnection(_ connection: NWConnection) {
        print("🔌 新建 TCP 连接，等待远端身份握手")
        var pendingRemoteName: String? = nil
        
        // 持续循环接收数据，等价 MCSession didReceiveData
        func receiveLoop() {
            connection.receive(minimumIncompleteLength: 1, maximumLength: 4096) { [weak self] data, contentContext, isComplete, error in
                guard let self = self else { return }
                // 连接断开
                if isComplete || error != nil {
                    print("❌ 连接断开，执行清理")
                    self.handleDisconnect(connection: connection)
                    return
                }
                guard let data = data, !data.isEmpty else {
                    receiveLoop()
                    return
                }
                // 还未握手身份：首包为设备名
                if pendingRemoteName == nil {
                    guard let name = String(data: data, encoding: .utf8),
                          !name.isEmpty else {
                        print("⚠️ 首包无法解析为UTF8设备名，继续等待握手")
                        receiveLoop()
                        return
                    }
                    pendingRemoteName = name
                    print("✅ 握手成功，远端设备名：\(name)")
                    // 存入连接池
                    self.connections[name] = connection
                    print("📦 存入连接池 key=\(name)")
                    // 通知 ActorSystem
                    self.actorySystem?.connectivityChangedFor(deviceName: name, to: true)
                    receiveLoop()
                    return
                }
                // 已完成身份握手：解析收到的数据
                print("✅ 已完成身份握手")
                self.handleIncomingRawData(data, connection: connection)
                receiveLoop()
            }
        }
        
        receiveLoop() // 启动接收循环
        connection.start(queue: nwQueue) // 启动 NWConnection，底层建立 TCP，推送接收回调
        
        // 连接就绪立即发送本机名做身份握手
        Task {
            let nameData = self.localSystemName.data(using: .utf8)!
            print("📤 向新连接发送本机身份：\(self.localSystemName)")
            do {
                try await self.sendRawData(nameData, on: connection)
                print("📤 身份包发送完成")
            } catch {
                print("❌ 发送本机身份包失败：\(error)")
            }
        }
    }
    
    /// JSON 解码消息、分发给 actorSystem、推送 response 通知
    private func handleIncomingRawData(_ data: Data, connection: NWConnection) {
        let decoder = JSONDecoder()
        // 查找当前连接对应的远端设备名
        guard let remoteName = connections.first(where: { $0.value === connection})?.key else {
            return
        }
        
        if let invocationMessage = try? decoder.decode(InvocationMessage.self, from: data) {
            // 模拟原 MCPeerID：只传名称给上层
            actorySystem?.didReceiveInvocation(invocationMessage, data: data, from: remoteName)
        }
        
        if let response = try? decoder.decode(TaskResponse.self, from: data) {
            NotificationCenter.default.post(name: .response, object: response)
        }
    }
    
    /// 连接断开：清理资源，发 .disconnected 通知，通知 actorSystem 移除可用节点
    private func handleDisconnect(connection: NWConnection) {
        guard let remoteName = connections.first(where: { $0.value === connection})?.key else {
            return
        }
        // 1. 从连接池移除对等端
        connections.removeValue(forKey: remoteName)
        // 2. 下发断开通知
        NotificationCenter.default.post(name: .disconnected, object: remoteName)
        // 3. 通知 actorySystem 该设备断开，state = false
        actorySystem?.connectivityChangedFor(deviceName: remoteName, to: false)
    }
    
    // MARK: - 资源释放
    deinit {
        listener?.cancel()
        browser?.cancel()
        connections.values.forEach { $0.cancel() }
        connections.removeAll()
    }
}

// MARK: - Helper methods
extension BonjourService {
    /// Create an 'NWTXTRecord' with the device ID for Bonjour discovery filtering.
    private func createTXTRecord(with id: String) -> NWTXTRecord {
        var record = NWTXTRecord()
        record[NetworkServiceConstants.deviceIdentifier] = id
        return record
    }
}
