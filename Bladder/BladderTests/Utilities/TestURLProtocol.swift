//
//  TestURLProtocol.swift
//  Bladder
//
//  Created by Sanny on 2026/5/26.
//
import Foundation

class TestURLProtocol: URLProtocol {
    //MARK: 适用于单个网络请求
    /// 记录最新的 请求
    static var lastRequest: URLRequest? {
        didSet {
            if let request = lastRequest {
                // 赋值瞬间，且 continuation 存在，发送
                continuation?.yield(request)
            }
        }
    }
    
    /// 需捕获所有的请求，故总是返回 true
    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }
    
    /// 只需返回给定的请求，无需修改
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }
    
    /// 加载请求，并将响应发送给客户端
    override func startLoading() {
        // 获取系统、网络氢气，及创建目标响应
        guard let client = client,
              let url = request.url,
              let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil) else {
                  fatalError("Client or URL missing.")
              }
        
        // 配置 client 方法：告知 client，实现的 URLProtocol 已为其生成了一个 Response 对象，一段数据，和已成功完成加载
        client.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client.urlProtocol(self, didLoad: Data())
        client.urlProtocolDidFinishLoading(self)
        
        // 获取请求
        guard let stream = request.httpBodyStream else {
            fatalError("Unexpected test scenario")
        }
        var copiedRequest = request // 复制一份，原始属性-只读
        copiedRequest.httpBody = stream.data
        Self.lastRequest = copiedRequest // 记录完整的URLRequest
    }
    
    override func stopLoading() {
        // 暂无操作
    }
    
    // MARK: 适用于多个网络请求，以流的形式返回请求
    static var continuation: AsyncStream<URLRequest>.Continuation?
    
    // 收集拦截到的请求，并通过异步流抛出
    static var requests: AsyncStream<URLRequest> = {
        AsyncStream { continuation in
            TestURLProtocol.continuation = continuation
        }
    }()
}
