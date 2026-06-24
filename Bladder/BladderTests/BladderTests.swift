//
//  BladderTests.swift
//  BladderTests
//
//  Created by Sanny on 2026/5/17.
//

import XCTest
@testable import Bladder

final class BladderTests: XCTestCase {
    /// 测试用的ViewModel：配置了拦截并记录所有网络请求的URLSession
    @MainActor
    var testBVM: BladderViewModel {
        let vm = BladderViewModel()
        vm.userName = "test" // 配置用户名
        // 特定网络会话配置
        let configuration = URLSessionConfiguration.default
        configuration.protocolClasses = [TestURLProtocol.self] // 发出的网络请求全部优先交给 TestURLProtocol 处理
        vm.urlSession = URLSession(configuration: configuration)
        
        // 更新休眠时间为 毫秒级，提高 testCountdown() 的测试速度
        vm.sleep = { try await Task.sleep(for: .nanoseconds($0)) }
        return vm
    }

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    // Given-When-Then
    func testSay() async throws {
        // Given
        let endpoint = "http://localhost:8080/chat/say"
        let expectedMessage = "Hello!"
        
        // When
        try await testBVM.say(expectedMessage) // 网络请求
        let lastRquest = try XCTUnwrap(TestURLProtocol.lastRequest) // 拦截的网络请求
        
        // Tehn
        // 验证：是否 将数据发送到正确的端点
        XCTAssertEqual(lastRquest.url?.absoluteString, endpoint)
        
        // 验证：是否 发送了正确的数据
        let httpBody = try XCTUnwrap(lastRquest.httpBody)
        let message = try XCTUnwrap(try? JSONDecoder().decode(Message.self, from: httpBody))
        XCTAssertEqual(message.message, expectedMessage)
    }
    
    func testCountdown() async throws {
        // Given
        let sended = "Hello!"
        let expectedMessages = ["3...", "2...", "1...", "🎉 \(sended)"]

        // When
        // 同时执行 发送请求 和 监听请求
        async let countdown: Void = await testBVM.countdown(to: sended)
        async let messages = try await TimeoutTask(seconds: 10) {
            await TestURLProtocol.requests
                .prefix(4)
                .compactMap(\.httpBody)
                .compactMap { data in
                    try? JSONDecoder().decode(Message.self, from: data).message
                }
                .reduce(into: []) { partialResult, message in
                    partialResult.append(message)
                }
        }.value
        
        let (_, messagesResult) = try await (countdown, messages)
        
        // Then
        XCTAssertEqual(messagesResult, expectedMessages)
    }
}
