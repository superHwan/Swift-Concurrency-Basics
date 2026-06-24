//
//  ImageDatabase.swift
//  EmojiArt
//
//  Created by Sanny on 2026/6/8.
//
// storage 的初始化需用异步可抛错函数实现，以提供切换域的await 使用（使用初始化器，shared 报错）
import Foundation
import UIKit

@globalActor actor ImageDatabase {
    static let shared = ImageDatabase()
    
    let imageLoader = ImageLoader()
    var storage: DiskStorage!
    /// 快速索引，持有已持久化到磁盘的文件名
    var storedImagesIndex = Set<String>()
    
    func setUp() async throws {
        // 切域
        storage = await DiskStorage()
        
        // 更新索引
        for fileURL in try await storage.persistedFiles() {
            storedImagesIndex.insert(fileURL.lastPathComponent) // fileName
        }
        
        await imageLoader.setUp() // 配置 ImageLoader 的 Memory 计数流
        
        // 配置 Disk 的计数流
        let stream = AsyncStream<Int> { continuation in
            onDiskAccessContinuation = continuation
        }
        await MainActor.run {
            onDiskAccess = stream
        }
    }
    
    /// 写文件到磁盘
    /// - Parameters:
    ///   - image: 待写入磁盘的图片
    ///   - key: 图片的 URL（服务器）
    func store(image: UIImage, forKey key: String) async throws {
        guard let pngData = image.pngData() else { // 获取图片 png 数据
            throw EmojiArtError.failedToGeneratePNGData(key)
        }
        let name = DiskStorage.fileName(for: key) // 获取图片对应的文件名
        try await storage.write(pngData, name: name) // 写入磁盘
        storedImagesIndex.insert(name) // 添加索引
    }
    
    
    /// 从 磁盘/内存/网络 获取图片
    /// - Parameter key: 图片的 URL
    /// - Returns: 图片
    func image(_ key: String) async throws -> UIImage {
        // 是否在内存
        let keys = await imageLoader.cache.keys // 必须本地化，如出现并发修改，会导致异常
        if keys.contains(key) {
            return try await imageLoader.image(key)
        }
        do { // 是否在磁盘
            let name = DiskStorage.fileName(for: key)
            if !storedImagesIndex.contains(name) { // 图片未持久化 - 不存在于磁盘
                throw EmojiArtError.fileDoesNotPersisted
            }
            
            let imgData = try await storage.read(name: name) // 从磁盘获取图片数据
            guard let uiImage = UIImage(data: imgData) else {
                throw EmojiArtError.invalidData
            }
            
            onDiskAccessCounter += 1 // 成功保存文件到磁盘
//            print("onDiskAccessCounter = \(onDiskAccessCounter)")
            
            // 存到内存，便于后续再次获取
            await imageLoader.add(uiImage, forKey: key)
            return uiImage
        } catch { // 网络获取
            let uiImage = try await imageLoader.image(key)
            try await store(image: uiImage, forKey: key)
            return uiImage
        }
    }
    
    /// 清空磁盘和文件索引
    func clear() async {
        for fileName in storedImagesIndex {
            try? await storage.remove(name: fileName)
        }
        
        storedImagesIndex.removeAll()
    }
    
    /// 清空内存数据
    func clearInMemoryAssets() async {
        await imageLoader.clear()
    }
    
    // MARK: 流-计数
    @MainActor private(set) var onDiskAccess: AsyncStream<Int>?
    
    private var onDiskAccessContinuation: AsyncStream<Int>.Continuation?
    private var onDiskAccessCounter: Int = 0 {
        didSet {
            onDiskAccessContinuation?.yield(onDiskAccessCounter)
        }
    }
    
    // 当 actor 从内存中释放时，结束流
    deinit {
        onDiskAccessContinuation?.finish()
    }
}
