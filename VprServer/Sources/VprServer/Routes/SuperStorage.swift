//
//  SuperStorage.swift
//  VprServer
//
//  Created by Sanny on 2026/4/30.
//
// 发送可下载的图片信息 + 下载图片
import Foundation
import Cocoa
import Vapor

struct DownloadFile: Content {
    let name: String
    let size: Int
    let date: Date
    
    init(nr: Int, type: String) {
        name = "graphics-project-ver-\(nr).\(type)"
        size = SuperStorage.imageFileSize(type: type)
        date = Date().addingTimeInterval(TimeInterval(nr*27*60*60 - 30*24*60*60))
    }
}

struct SuperStorage {
    static func imageURL(type: String) -> URL {
        URL(fileURLWithPath: NSTemporaryDirectory().appending("concurrency-book-image.\(type)"))
    }
    
    static func imageFileSize(type: String) -> Int {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: imageURL(type: type).path(percentEncoded: true)),
              let size = attributes[FileAttributeKey.size] as? Int else {
            return 0
        }
        return size
    }
    
    static let files = (1...3).flatMap { [DownloadFile(nr: $0, type: "tiff"), DownloadFile(nr: $0, type: "jpeg")] }
    
    static func routes(_ app: Application) throws {
        // tiff: 800 * 1200
        guard let img = NSImage(gradientColors: [.magenta, .cyan, .purple], imageSize: .init(width: 800, height: 1200)),
              let tiffData = img.tiffRepresentation else {
            throw ImageError.tiffCreationError
        }
        try tiffData.write(to: imageURL(type: "tiff"))
        
        // jpeg: 2000 * 3000
        guard let img = NSImage(gradientColors: [.red, .systemPink, .systemOrange], imageSize: .init(width: 2000, height: 3000)),
              let tiffData = img.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiffData),
              let jpegData = bitmap.representation(using: .jpeg, properties: [NSBitmapImageRep.PropertyKey.compressionFactor : 1.0]) else {
            throw ImageError.jpegCreationError
        }
        try jpegData.write(to: imageURL(type: "jpeg"))
        
        // MARK: routes
        // /files/list
        /// 可下载的资源文件列表（JSON）
        app.get("files", "list") { req -> Response in
            let responseData = try! JSONEncoder().encode(files)
            return Response(body: .init(data: responseData))
        }
        
        /// 文件在存储空间的状态：占用空间 + 重复文件数量（纯文本）
        app.get("files", "status") { req -> Response in
            // Using ?% of available spaces, ? duplicate files.
            let occupied = (1...80).randomElement()!
            let duplicated = (1...900).randomElement()!
            let statesString = "Using \(occupied)% of available spaces, \(duplicated) duplicate files."
            
            return Response(body: .init(string: statesString))
        }
        
        // /files/download?
        /// 下载，值以流的形式传出
        app.get("files", "download") { req -> Response in
            // 检验文件名
            guard let name = try? req.query.decode(String.self),
                  let file = files.first(where: { $0.name == name}),
                  let ext = file.name.components(separatedBy: ".").last,
                  let data = try? Data(contentsOf: imageURL(type: ext)) else {
                let responseData = try! JSONSerialization.data(withJSONObject: ["Error": "File Not Found"], options: .prettyPrinted)
                return Response(body: .init(data: responseData))
            }
            
            // 返回 partial response
            // 检查客户端是否请求“字节范围”：客户端需在 Header 里传入 Range: bytes:0-1000 才进入这里，通过 addValue(_:forHTTPHeaderField:) 设定
            if req.headers.range?.unit == .bytes,
               let firstRange = req.headers.range?.ranges.first,
               case HTTPHeaders.Range.Value.within(let start, let end) = firstRange {
                
                let dataChunk = data[start...end] // 截取数据中对应范围的片段
                
                let response = Response(body: .init(data: dataChunk)) // 创建响应，只返回这一段数据
                response.status = .partialContent // 必须返回 206 Partial Content 状态码
                // 响应头：告诉客户端的信息
                // 本次返回的数据长度
                response.headers.add(name: .contentLength, value: "\(end - start + 1)")
                // 本次范围是 “开始-结束/总大小”，如 0-1000/10000
                response.headers.add(name: .contentRange, value: "bytes \(start) - \(end)/\(imageFileSize(type: ext))")
                // 文件名
                response.headers.add(name: .contentDisposition, value: "filename=\"\(file.name)\"")
                return response
            }
            
            // 减缓下载速度，可让用户取消下载
            let chunk = 1_000_000
            
            // 定时任务：发送频次 1次/s，发送量以 1_000_000 累加，直到完成（data.count），以流的形式发送数据片段
            let response = Response(body: .init(stream: { writer in
                @Sendable func sendNext(offset: Int) {
                    guard offset < data.count else {
                        writer.write(.end, promise: nil)
                        return
                    }
                    
                    let endIndex = min(offset + chunk, data.count)
                    let slice = data[offset..<endIndex]
                    
                    writer.write(.buffer(.init(data: slice)), promise: nil)
                    
                    // 流：每秒一段
                    req.eventLoop.scheduleTask(in: .seconds(1)) {
                        sendNext(offset: endIndex)
                    }
                }
                
                sendNext(offset: 0)
            }))
            
            response.headers.add(name: .contentType, value: "application/octet-stream")
            return response
        }
    }
}
