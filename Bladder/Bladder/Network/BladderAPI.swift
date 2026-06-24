//
//  BladderAPI.swift
//  Bladder
//
//  Created by Sanny on 2026/5/18.
//

import Foundation

struct BladderAPI {
    enum EndPoint {
        case say
        case room(String)
        
        static var baseURL = URL(string: "http://localhost:8080/chat")
        
        var url: URL? {
            switch self {
            case .say: // http://localhost:8080/chat/say
                return EndPoint.baseURL?.appending(path: "say")
            case .room(let userNameQuery): // http://localhost:8080/chat/room?\(userNameQuery)
                return EndPoint.baseURL?.appending(path: "room").appending(queryItems: [URLQueryItem(name: userNameQuery, value: nil)])
            }
        }
    }
}
/*
 {"activeUsers": 4}
 {"id": "...", "message": "Mr Anderson connected", "date": "..."}
 */
