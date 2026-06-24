//
//  ImageFile.swift
//  EmojiArt
//
//  Created by Sanny on 2026/5/31.
//
import Foundation

struct ImageFile: Identifiable, Codable, Equatable, Hashable {
    let id = UUID()
    let name: String
    let url: String // 样式为 /gallery/image?16
    let price: Double
    let checksum: String
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    enum CodingKeys: CodingKey {
        case name, url, price, checksum
    }
    
    init(name: String, url: String, price: Double, checksum: String) {
        self.name = name
        self.url = url
        self.price = price
        self.checksum = checksum
    }
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.url = try container.decode(String.self, forKey: .url)
        self.price = try container.decode(Double.self, forKey: .price)
        self.checksum = try container.decode(String.self, forKey: .checksum)
    }
    
    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.name, forKey: .name)
        try container.encode(self.url, forKey: .url)
        try container.encode(self.price, forKey: .price)
        try container.encode(self.checksum, forKey: .checksum)
    }
}
