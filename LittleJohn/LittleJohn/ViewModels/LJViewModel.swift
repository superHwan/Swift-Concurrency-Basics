//
//  LJViewModel.swift
//  LittleJohn
//
//  Created by Sanny on 2026/4/25.
//
// 关键：解码流
import Combine
import Foundation

class LJViewModel: ObservableObject {
    @Published private(set) var tickerSymbols: [Stock] = []
    
    func startTicker(_ selectedSymbols: [String]) async throws {
        guard let url = LJAPI.EndPoint.ticker(selectedSymbols.joined(separator: ",")).url else {
            throw URLError(.badURL)
        }
        
        // 获取 流 + 网络响应
        let (stream, response) = try await liveURLSession.bytes(from: url) // 持续不断的字节流（AsyncBytes）
        
        // 检查 网络响应
        guard let response = response as? HTTPURLResponse,
              response.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        // 解码流（已知 每行为一份有效数据）
        for try await line in stream.lines {
            let data = Data(line.utf8)
            let sortedSymbols = try JSONDecoder().decode([Stock].self, from: data)
                .sorted {
                    $0.name < $1.name
                }
            
            tickerSymbols = sortedSymbols
        }
        
        // 中途出现网络中断(理应持续在 for-await-in，但因中断进入下面的语句)
        tickerSymbols.removeAll()
    }
    
    /// 获取可用的 Stock 的 name 值
    func availableSymbols() async throws -> [String] {
        guard let url = LJAPI.EndPoint.symbols.url else {
            throw URLError(.badURL)
        }
        
        // 获取 数据 + 网络请求
        let (data, response) = try await URLSession.shared.data(from: url)
        
        // 检查网络请求
        guard let response = response as? HTTPURLResponse,
              response.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        // 解码
        guard let decodedData = try? JSONDecoder().decode([String].self, from: data) else {
            throw URLError(.cannotDecodeContentData)
        }
        return decodedData
    }
   
    // 请求能无限期运行，便于从服务器接收实时更新的值
    private lazy var liveURLSession: URLSession = {
        var configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = .infinity
        return URLSession(configuration: configuration)
    }()
}
