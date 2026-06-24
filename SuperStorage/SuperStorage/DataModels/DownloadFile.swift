//
//  DownloadFile.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/6.
//
import Foundation
// 网络数据，可供下载的文件信息
struct DownloadFile: Codable, Identifiable, Equatable {
    var id: String { name }
    let name: String
    let size: Int
    let date: Date
}

// 正在下载的文件信息
struct DownloadFileInfo: Identifiable, Equatable {
    let id = UUID()
    let name: String
    var progress: Double
}

extension DownloadFile {
    var mbSize: String {
        sizeFormatter.string(fromByteCount: Int64(size))
    }
}
