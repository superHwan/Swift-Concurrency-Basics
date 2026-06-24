//
//  DiskStorage.swift
//  EmojiArt
//
//  Created by Sanny on 2026/6/8.
//
// @ImageDatabase 确保所有 DiskStorage 实例在同一串行队列进行，避免同时修改同一文件，导致崩溃
import Foundation

@ImageDatabase
final class DiskStorage {
    private var folder: URL // 存储所有图片的文件夹地址
    
    /// 格式化文件名：/gallery/image?6 → gallery_image_6
    nonisolated static func fileName(for path: String) -> String {
        return path.dropFirst()
            .components(separatedBy: .punctuationCharacters) // 以标点符号作分隔符
            .joined(separator: "_")
    }
    
    /// 创建持久化存储的文件夹，并持有地址
    init() {
        guard var supportFolderURL =
                FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            fatalError("Couldn't open the application support folder.")
        }
        
        supportFolderURL.append(path: "database") // 添加后缀
        
        // 指定地址创建目录，且无父目录无指定文件属性
        do {
            try FileManager.default.createDirectory(at: supportFolderURL,
                                                    withIntermediateDirectories: true,
                                                    attributes: nil)
        } catch {
            fatalError("Couldn't create the appliation support folder.")
        }
        
        folder = supportFolderURL
    }
    
    /// 写入文件到指定地址
    func write(_ data: Data, name: String) throws {
        try data.write(to: folder.appending(path: name))
    }
    
    /// 读取指定地址到文件数据
    func read(name: String) throws -> Data {
        return try Data(contentsOf: folder.appending(path: name))
    }
    
    /// 删除指定地址的文件数据
    func remove(name: String) throws {
        try FileManager.default.removeItem(at: folder.appending(path: name))
    }
    
    /// 获取磁盘中所有文件地址
    func persistedFiles() throws -> [URL] {
        var result: [URL] = []
        
        // 获取枚举器
        guard let enumerator =
                FileManager.default.enumerator(at: folder, includingPropertiesForKeys: []) else {
            throw EmojiArtError.openFolderFailed
        }
        
        // 迭代
        for case let fileURL as URL in enumerator {
            result.append(fileURL)
        }
        
        return result
    }
}
/*
 for url in enumerator {
     if case let fileurl as URL = url {
         result.append(fileurl)
     }
 }
 */
