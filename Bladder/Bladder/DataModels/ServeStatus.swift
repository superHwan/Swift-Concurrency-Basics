//
//  ServeStatus.swift
//  Bladder
//
//  Created by Sanny on 2026/5/18.
//
// 处理服务端： {"activeUsers": 4}

struct ServeStatus: Codable {
    let activeUsers: Int
}
