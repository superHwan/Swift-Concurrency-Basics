//
//  Gallery.swift
//  VprServer
//
//  Created by Sanny on 2026/5/29.
//
import Vapor
import Foundation
import AppKit

/// 图片模型（纯数据结构）
struct ImageFile: Content {
    let name: String
    let url: String
    let price: Double
    let checksum: String
    
    init(nr: Int, name: String) {
        self.name = name.applyingTransform(.toUnicodeName, reverse: false)!
            .replacingOccurrences(of: "\\N", with: "")
            .components(separatedBy: CharacterSet.punctuationCharacters)
            .joined()
            .components(separatedBy: .whitespaces)
            .map { $0.capitalized }
            .joined(separator: " ")
        
        self.url = "/gallery/image?\(nr)"
        self.price = Double.random(in: 5...1000)
        self.checksum = UUID().uuidString
    }
}

/// emojis 数据 + 纯工具函数
enum EmojiDataContainer {
    // emojis 数据
    static let emojis = ["😀", "😃", "😄", "😁", "😆", "🥹",
                         "🐶", "🐱", "🐻", "🐹", "🐰", "🦊",
                         "🍏", "🍎", "🍐", "🍊", "🍋", "🍋‍🟩",
                         "⚽️", "🏀", "🏈", "⚾️", "🥎", "🎾",
                         "🚗", "🚕", "🚙", "🚌", "🚎", "🏎️",
                         "⌚️", "📱", "📲", "💻", "⌨️", "🖥️",
                         "🩷", "❤️", "🧡", "💛", "💚", "🩵"]
    
    /// emojis 添加渐变背景后形成的 png 图片格式的数据
    static func image(nr: Int) -> Data {
        // FEF9D7, D299C2
        let reds: [NSColor] = [NSColor(red: 0.996, green: 0.976, blue: 0.843, alpha: 1),
                               NSColor(red: 0.824, green: 0.6, blue: 0.761, alpha: 1)]
        // A93a5cf, E4EFE9
        let blues: [NSColor] = [NSColor(red: 0.576, green: 0.647, blue: 0.812, alpha: 1),
                               NSColor(red: 0.894, green: 0.937, blue: 0.914, alpha: 1)]
        // C1DFC4, DEECDD
        let greens: [NSColor] = [NSColor(red: 0.757, green: 0.875, blue: 0.769, alpha: 1),
                               NSColor(red: 0.871, green: 0.925, blue: 0.867, alpha: 1)]
        let gradientColors: [NSColor]
        
        // 只提供三种渐变，故 % 3
        switch nr % 3 {
        case 0:
            gradientColors = reds
        case 1:
            gradientColors = blues
        case 2:
            gradientColors = greens
        default:
            fatalError("Impossible")
        }
        
        // 线性渐变上绘制 emoji
        let image = NSImage(gradientColors: gradientColors, imageSize: .init(width: 360, height: 650), emoji: emojis[nr], emojiPlace: NSPoint(x: 70, y: 250))
        
        
        let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil)!
        let bitmapRep = NSBitmapImageRep(cgImage: cgImage) // 使用位图渲染 cgImage
        let pngData = bitmapRep.representation(using: .png, properties: [:])!
        return pngData
    }
}

/// 图片数据缓存区
actor EmojiService {
    static let shared = EmojiService() // 单例模式
    
    let images: [ImageFile]
    /// 序号与对应的图片数据
    private var cache = [Int : Data]()
    
    // 缓存数据
    private init() {
        let pairs = EmojiDataContainer.emojis.enumerated().map { pair in
            let data = EmojiDataContainer.image(nr: pair.offset)
            return (pair.offset, pair.element, data)
        }
        
        self.images = pairs.map {
            ImageFile(nr: $0.0, name: $0.1)
        }
        
        for p in pairs {
            self.cache[p.0] = p.2
        }
    }
    
    func getImageData(for nr: Int) -> Data {
        cache[nr] ?? Data()
    }
}

struct Gallery {
    static let eService = EmojiService.shared
    
    static func routes(_ app: Application) throws {
        
        app.get("gallery", "images") { req -> Response in
            let responseImages = [eService.images]
                .flatMap { $0 }
                .shuffled()
            let responseData = try! JSONEncoder().encode(responseImages)
            return Response(body: .init(data: responseData))
        }
        
        app.get("gallery", "image") { req -> Response in
            guard let number = try? req.query.decode(Int.self),
                  number % 10 > 0,
                  number < eService.images.count else {
                let responseData = try! JSONSerialization.data(withJSONObject: ["error" : "File Not Found!"], options: .prettyPrinted)
                return Response(body: .init(data: responseData))
            }
            
            
            let imgData = await eService.getImageData(for: number) // actor 上函数的使用，确保安全
            let response = Response(status: .ok, body: .init(data: imgData))
            response.headers.add(name: .contentType, value: "applicaiton/octet-stream")
            response.headers.add(name: .contentDisposition, value: "filename=\"\(number).tiff\"")
            return response
        }
    }
}
