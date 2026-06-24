//
//  ImageLoader.swift
//  EmojiArt
//
//  Created by Sanny on 2026/6/4.
//
// 从服务器获取图片资源，并将其缓存到本地属性（app 退出时，需重新获取）
// 不直接提供，由 ImageDatabase 提供
import UIKit
import Combine

actor ImageLoader: ObservableObject {
    /// 图片状态
    enum DownloadState {
        case inProgress(Task<UIImage, Error>)
        case completed(UIImage)
        case failed
    }
    
    private(set) var cache: [String : DownloadState] = [:]
    
    /// 将下载完成的图片，保存到本地（inProgress 状态转 completed 状态）
    func add(_ image: UIImage, forKey key: String) {
        cache[key] = .completed(image)
    }
    
    /// 根据状态获取图片
    func image(_ serverPath: String) async throws -> UIImage {
        // key 存在
        if let state = cache[serverPath] {
            switch state {
            case .inProgress(let task): // 等待下载完成
                return try await task.value
            case .completed(let uIImage): // 已下载，返回缓存中的结果
                inMemoryAccessCount += 1 // 累积计数
//                print("inMemoryAccessCount = \(inMemoryAccessCount)")
                return uIImage
            case .failed:
                throw EmojiArtError.downloadFailed
            }
        }
        
        // key 不存在：下载，并处理任务返回结果
        let download: Task<UIImage, Error> = Task.detached {
            guard let url = await EmojiArtAPI.EndPoint.image(serverPath).url else {
                throw URLError(.badURL)
            }
            
            let data = try await URLSession.shared.data(from: url).0
            
//            return try await UIImage.resizedImageWithImageIO(data, to: CGSize(width: 200, height: 200))
            return try await UIImage.resizeWithvImage(data, to: CGSize(width: 200, height: 200))
        }
        
        cache[serverPath] = .inProgress(download)
        
        // 处理下载任务的返回结果
        do { // 成功下载
            let result = try await download.value
            add(result, forKey: serverPath)
            return result
        } catch { // 下载失败
            cache[serverPath] = .failed
            throw error
        }
    }
    
    /// 清空本地数据
    func clear() {
        cache.removeAll()
    }
    
    //MARK: 实时更新内存数量
    @MainActor private(set) var inMemoryAccess: AsyncStream<Int>? // 供 UI 使用的流，其续体发布实时内存计数
    
    private var inMemoryAccessContinuation: AsyncStream<Int>.Continuation? // 持有流的续体，用于同步更新
    private var inMemoryAccessCount: Int = 0 {
        didSet { // 有新值到，就通过续体发送出去
            inMemoryAccessContinuation?.yield(inMemoryAccessCount)
        }
    }
    
    func setUp() async {
        let stream = AsyncStream<Int> { continuation in
            inMemoryAccessContinuation = continuation
        }
        // 切换域
        await MainActor.run {
            inMemoryAccess = stream
        }
    }
    
    // 当 actor 从内存中释放时，结束流
    deinit {
        inMemoryAccessContinuation?.finish()
    }
}
