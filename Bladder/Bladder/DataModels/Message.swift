//
//  Message.swift
//  Bladder
//
//  Created by Sanny on 2026/5/18.
//
// 视图呈现消息的类型（系统 / 对话）
// {"activeUsers": 4}
// {"id": "...", "message": "Mr Anderson connected", "date": "..."}
import Foundation

struct Message: Codable, Identifiable, Hashable {
    let id: UUID
    let user: String?
    let message: String
    var date: Date
    
    nonisolated init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.user = try container.decodeIfPresent(String.self, forKey: .user)
        self.message = try container.decode(String.self, forKey: .message)
        self.date = try container.decode(Date.self, forKey: .date)
    }
    
    init(id: UUID, user: String?, message: String, date: Date) {
        self.id = id
        self.user = user
        self.message = message
        self.date = date
    }
}

/// 系统消息用的便利构造器
extension Message {
    init(message: String) {
        self.init(id: UUID(), user: nil, message: message, date: Date())
    }
}
