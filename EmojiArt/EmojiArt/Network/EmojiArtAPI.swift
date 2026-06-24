//
//  EmojiArtAPI.swift
//  EmojiArt
//
//  Created by Sanny on 2026/5/31.
//
import Foundation

struct EmojiArtAPI {
    enum EndPoint {
        case images
        case image(String)
        
        static let base: String = "http://localhost:8080"
        
        var url: URL? {
            switch self {
            case .images: // http://localhost:8080/gallery/images
                let full = EmojiArtAPI.EndPoint.base + "/gallery/images"
                return URL(string: full)
            case .image(let serverPath): // http://localhost:8080/gallery/image?8
                let full = EmojiArtAPI.EndPoint.base + serverPath
                return URL(string: full)
            }
        }
    }
}
