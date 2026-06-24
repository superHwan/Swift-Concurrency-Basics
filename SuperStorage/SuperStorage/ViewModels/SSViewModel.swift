//
//  SSViewModel.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/2.
//
// 数据样式在 SSAPI 中
import Combine
import Foundation

class SSViewModel: ObservableObject {
    /// 正在下载的文件
    @Published var downloads: [DownloadFileInfo] = []
    /// 停止正在下载的内容
    @MainActor var stopDownloads = false
    @MainActor func reset() {
        stopDownloads = false
        downloads.removeAll()
    }
    
    /// 支持部分预览的图片格式，视为支持范围下载。true - jpeg格式，支持部分预览
    @TaskLocal static var supportsPartialDownloads = false
    
    // MARK: async let 调用
    /// 服务器上可供下载的文件
    func availableFiles() async throws -> [DownloadFile] {
        guard let url = SSAPI.EndPoint.list.url else {
            throw URLError(.badURL)
        }
        
        // 获得 数据 + 响应
        let (data, response) = try await URLSession.shared.data(from: url)
        
        // 检查响应
        guard let response = response as? HTTPURLResponse,
              response.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        // 解码数据
        guard let decodedData = try? JSONDecoder().decode([DownloadFile].self, from: data) else {
            throw URLError(.cannotDecodeRawData)
        }
        return decodedData
    }
    
    /// 获取服务器状态
    func status() async throws -> String {
        guard let url = SSAPI.EndPoint.status.url else {
            throw URLError(.badURL)
        }
        
        // 获得数据 + 响应
        let (data, response) = try await URLSession.shared.data(from: url)
        
        // 检查响应
        guard let response = response as? HTTPURLResponse,
              response.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        // 解码数据
        return String(decoding: data, as: UTF8.self) // 正确
    }
    
    // MARK: @MainActor 的使用
    /// 从服务器中下载文件，下载进度 0 直接到 1
    func dowload(file: DownloadFile) async throws -> Data {
        guard let url = SSAPI.EndPoint.download(file.name).url else {
            throw URLError(.badURL)
        }
        
        await addDownload(name: file.name) // 添加待下载文件
        
        // 获得数据 + 响应
        let (data, response) = try await URLSession.shared.data(from: url)
        await updateDownload(name: file.name, progress: 1.0) // 下载完成
        
        // 检查响应
        guard let response = response as? HTTPURLResponse,
              response.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        return data
    }
    
    // MARK: AsyncSequence + Partial Request
    /// 从服务器中下载文件，利用 downloads 更新其下载进度，下载进度 0 逐渐变 1
    func downloadWithProgress(file: DownloadFile) async throws -> Data {
        return try await downloadWithProgress(fileName: file.name, name: file.name, size: file.size)
    }
    
    // ⚠️：服务端提供的文件为图片，根据图片后缀jpeg/tiff + 已下载大小，判断是否能呈现图片
    /// 从服务器中下载文件，并根据已下载大小与总大小的比例，更新下载进度
    private func downloadWithProgress(fileName: String, name: String, size: Int, offset: Int? = nil) async throws -> Data {
        // 第一步：获取异步序列（字节流） + 检查是否为范围请求
        guard let url = SSAPI.EndPoint.download(fileName).url else {
            throw URLError(.badURL)
        }
        await addDownload(name: name) // 添加到下载区 downloads
        
        let result: (downloadStream: URLSession.AsyncBytes, response: URLResponse) // 请求的返回值
        
        if let offset { // partial request，下载 offset到size部分的内容
            let urlRequest = URLRequest(url: url, offset: offset, length: size) // 设置 Range 头
            result = try await URLSession.shared.bytes(for: urlRequest) // 获取 数据 + 响应
            // 检查响应
            guard let response = result.response as? HTTPURLResponse,
                  response.statusCode == 206 else {
                throw URLError(.badServerResponse)
            }
        } else { // standard request，下载完整内容
            result = try await URLSession.shared.bytes(from: url)
            // 检查响应
            guard let response = result.response as? HTTPURLResponse,
                  response.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
        }
        
        // 第二步：处理异步序列（字节流）
        var iterator = result.downloadStream.makeAsyncIterator()
        var accumulator = ByteAccumulator(name: name, size: size)
        // 外循环：是否已暂停下载，和已完成下载
        while await !stopDownloads, !accumulator.checkCompleted() {
            // 内循环：单组是否已下载完成，和 是否仍有字节可迭代
            while !accumulator.isBatchCompleted,
                  let byte = try await iterator.next() {
                accumulator.append(byte) // 下载
            }
            
            // 每组下载完后，更新下载进度
            let progress = accumulator.progress
            Task.detached(priority: .medium) {
                await self.updateDownload(name: name, progress: progress)
            }
        }
        
        // 判断是否已取消下载，和当前文件是否支持部分预览；不支持-抛错，不返回数据
        if await stopDownloads, !Self.supportsPartialDownloads {
            throw CancellationError()
        }
        
        return accumulator.data
    }
    
    // MARK: 分段下载
    func multiDownloadWithProgress(file: DownloadFile) async throws -> Data {
        // 将文件总大小，分成 count 份，并根据每份次序，提供不同起始下载位
        func partInfo(index: Int, of count: Int) -> (name: String, size: Int, offset: Int) {
            let standardPartialSize = (file.size + count - 1) / count // 单组大小
            let partOffset = index * standardPartialSize // 该组下载对应起始位
            let partSize = min(standardPartialSize, file.size - partOffset) // 处理最后一组可能大小较小的情况
            let partName = "\(file.name) (part \(index + 1))"
            return (partName, partSize, partOffset)
        }
        
        // 分四份
        let total = 4
        let pieces = (0..<total).map {
            partInfo(index: $0, of: total)
        }
        
        // 通过 TaskGroup 获取四个下载任务，并按原始顺序拼接（下载返回顺序 != 分段顺序）
        var fileData: Data = Data()
        try await withThrowingTaskGroup(of: (index: Int, data: Data).self) { group in
            // 循环添加并发任务
            for (index, piece) in pieces.enumerated() {
                group.addTask {
                    let data = try await self.downloadWithProgress(fileName: file.name, name: piece.name, size: piece.size, offset: piece.offset)
                    return (index, data)
                }
            }
            
            // 收集结果
            var fileParts: [(index: Int, data: Data)] = []
            for try await result in group {
                fileParts.append(result)
            }
            
            // 按索引排序
            fileParts.sort { $0.index < $1.index }
            
            // 拼接数据
            for part in fileParts {
                fileData.append(part.data)
            }
        }
        
        return fileData
    }
}

// 由于下面函数与更新 UI 相关，又被异步函数调用，故要确保在主线程运行，添加 @MainActor 修饰
extension SSViewModel {
    /// 创建并添加下载文件到下载区 downloads
    @MainActor func addDownload(name: String) {
        let downloadFileInfo = DownloadFileInfo(name: name, progress: 0.0)
        downloads.append(downloadFileInfo)
    }
    
    /// 更新正在下载的文件的下载状态
    @MainActor func updateDownload(name: String, progress: Double) {
        // 获取到下载对象后，更新该对象的 progress 属性值
        if let index = downloads.firstIndex(where: { $0.name == name} ) {
            var info = downloads[index]
            info.progress = progress
            downloads[index] = info
        }
    }
}
