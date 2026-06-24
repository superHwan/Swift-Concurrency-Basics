//
//  AppConstants.swift
//  Bladder
//
//  Created by Sanny on 2026/5/20.
//
import Foundation

struct AppConstants {
    struct Data {
        static let serverMessage: [Message] = [
            Message(message: "1 active users"),
            Message(id: UUID(), user: "Sanny", message: "Sanny Message 1", date: Date()),
            Message(id: UUID(), user: "Bottley", message: "Bottley Message 1", date: Date()),
            Message(id: UUID(), user: "Sanny", message: "Sanny Message 2", date: Date()),
            Message(id: UUID(), user: "Bottley", message: "Bottley Message 2", date: Date()),
        ]
    }
}
