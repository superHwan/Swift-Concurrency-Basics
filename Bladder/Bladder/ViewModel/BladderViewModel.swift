//
//  BladderViewModel.swift
//  Bladder
//
//  Created by Sanny on 2026/5/17.
//
import Foundation
import Combine
import UIKit
import CoreLocation

@MainActor
class BladderViewModel: ObservableObject {
    var userName = "" // 用户登陆时输入
    @Published var messages: [Message] = []
    
    var urlSession = URLSession.shared
    
    // 委托相关
    private let manager = CLLocationManager()
    private var delegate: ChatLocationDelegate?
    
    /// 休眠时间（测试时，可指定为毫秒级）
    var sleep: (Int) async throws -> Void = {
        try await Task.sleep(for: .seconds($0))
    }
    
    nonisolated init() {
    }
    
    /// 向服务器发送 Message 类型的消息
    func say(_ text: String, isSystemMessage: Bool = false) async throws {
        // 验证
        if text.isEmpty { return }
        guard let url = BladderAPI.EndPoint.say.url else { throw URLError(.badURL) }
        
        // 获取待上传的数据
        let newMessage = Message(id: UUID(), user: isSystemMessage ? nil : userName, message: text, date: Date())
        // 编码数据
        let encoded = try JSONEncoder().encode(newMessage)
        
        // 配置上传请求
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = encoded
        
        // 上传
        let (_, urlReponse) = try await urlSession.data(for: request)
        guard let response = urlReponse as? HTTPURLResponse,
              response.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
    }
    
    /// 开启新对话
    func chat() async throws {
        // 验证
        guard
            let userNameQuery = userName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed), // 不可识别部分转换为 URL query 可识别部分
            let url = BladderAPI.EndPoint.room(userNameQuery).url else {
            throw URLError(.badURL)
        }
        
        // 连接
        let result: (chatStream: URLSession.AsyncBytes, urlResponse: URLResponse) // 网络请求返回值
        result = try await liveURLSession.bytes(from: url)
        // 验证响应
        guard (result.urlResponse as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        print("Start Live Chat")
        
        // 处理数据 - 字节流
        try await withTaskCancellationHandler {
            try await readMessage(stream: result.chatStream)
        } onCancel: { // 关闭对话 - 清空已有聊天内容
            print("End Live Chat")
            Task { @MainActor in
                messages = [] // 与 UI 相关的更新，需 @MainActor 在主线程处更新
            }
        }
    }
    
    /// 处理服务器返回的信息（字节流，单行=单个对象，系统信息 + 对话）
    private func readMessage(stream: URLSession.AsyncBytes) async throws {
        // 读取服务端返回的 系统信息：ServeStatus（样式：{"activeUsers": 4}）
        var iterator = stream.lines.makeAsyncIterator() // 以行为单位的迭代器
        guard let statusStream = try await iterator.next() else {
            throw URLError(.badServerResponse)
        }
        
        guard let statusData = statusStream.data(using: .utf8),
              let decodedStatus = try? JSONDecoder().decode(ServeStatus.self, from: statusData) else {
            throw URLError(.cannotDecodeRawData)
        }
        
        messages.append(Message(message: "\(decodedStatus.activeUsers) active users"))
        // 监听 app 状态（重新进入/退出）
        let notifications = Task {
            await observeAppStatus()
        }
        defer { // 对话结束/异常时，关闭监听
            notifications.cancel()
        }
        
        // 读取服务端返回的 回复消息：Message（样式：{"id": "...", "message": "Mr Anderson connected", "date": "..."}）
        for try await line in stream.lines {
            guard let messageData = line.data(using: .utf8),
                  let decodedMessage = try? JSONDecoder().decode(Message.self, from: messageData) else {
                throw URLError(.cannotDecodeRawData)
            }
            
            messages.append(Message(id: decodedMessage.id, user: decodedMessage.user,
                                    message: decodedMessage.message, date: decodedMessage.date))
        }
    }
    
    /// 倒计时3s后，发送用户的最新消息到服务器
    func countdown(to message: String) async throws {
        guard !message.isEmpty else { return }
        /// AsyncStream 仿 Timer
        var countdown: Int = 3 // 剩余时间
        
        // 间隔 1s 发送一次消息
        let count = AsyncStream<String> {
            if countdown < 0 { // 发送完毕
                return nil
            }
            
            do {
//                try await Task.sleep(nanoseconds: 1_000_000_000)
                try await self.sleep(1)
            } catch {
                return nil
            }
            defer { countdown -= 1 }
            
            if countdown > 0 {
                return "\(countdown)..."
            } else {
                return "🎉 \(message)"
            }
        }
        
        // 监听 AsyncStream 产生的值，并发送给服务器
        for await message in count {
            try await say(message)
        }
    }
    
    /// 分享地址（续体的使用 - 委托/回调模式）
    func shareLocation() async throws {
        // 格式：(latitude, longtitude)
        let location: CLLocation = try await withCheckedThrowingContinuation { [weak self] continuation in
            guard let self = self else { return } // 显式捕获 self 后，可隐式使用 self.
            
            delegate = ChatLocationDelegate(manager: manager, continuation: continuation)
            
            let status = manager.authorizationStatus
            
            if status == .notDetermined {
                manager.requestWhenInUseAuthorization()
            } else if status == .authorizedAlways || status == .authorizedWhenInUse {
                manager.startUpdatingLocation()
            }
        }
        print(location.description)
        manager.stopUpdatingLocation()
        delegate = nil
        
        // 只有两种返回值：(String, nil), (nil, Error)
        let address: String = try await withCheckedThrowingContinuation { continuation in
            AddressEncoder.addressFor(location: location) { address, error in
                switch (address, error) {
                case (nil, .some(let error)):
                    continuation.resume(throwing: error)
                case (let address?, nil):
                    continuation.resume(returning: address)
                case (nil, nil):
                    continuation.resume(throwing: BladderError.unknown(message: "Address encoding failed"))
                case (let address?, let error?):
                    continuation.resume(returning: address)
                    print("\(#file), \(#function) error: \(error)")
                }
            }
        }
        
        // 发送给服务器
        try await say("📍 \(address)")
    }
    
    /// 监听 app 状态（退出/重新进入），并发送最新状态到服务端
    private func observeAppStatus() async {
        // 退出
        Task {
            for await _ in NotificationCenter.default.notifications(for: UIApplication.willResignActiveNotification) {
                try? await say("\(userName) went away", isSystemMessage: true)
            }
        }
        
        // 重新进入
        Task {
            for await _ in NotificationCenter.default.notifications(for: UIApplication.didBecomeActiveNotification) {
                try? await say("\(userName) came back", isSystemMessage: true)
            }
        }
    }
    
    /// 接收实时更新的值的会话
    private var liveURLSession: URLSession {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = .infinity // 无限期等待下次
        return URLSession(configuration: configuration)
    }
}
