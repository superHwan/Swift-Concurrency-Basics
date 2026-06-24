//
//  BonjourError.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/18.
//

import Foundation

enum BonjourError: LocalizedError {
    // MARK: 连接/对等端相关
    case peerDisconnected(name: String)
    case peerNotFound(name: String)
    
    // MARK: 消息收发、序列化
    case encodeFailed(underlying: Error)
    case decodeFailed(underlying: Error)
    case requestTimeout
    case resultNotFound
    
    // MARK: Bonjour/Network 底层转发
    case networkFailed(underlying: Error)
    
    // MARK: ActorSystem 业务异常
    case remoteInvocationFailed(resonse: String)
    
    var errorDescription: String? {
        switch self {
        case .peerDisconnected(let name):
            return "Peer '\(name)' not connected anymore."
        case .peerNotFound(let name):
            return "Peer '\(name)' not founc in active connections."
        case .encodeFailed(let error):
            return "Failed to encode invocation payload."
        case .decodeFailed(let error):
            return "Failed to decode incoming network message."
        case .requestTimeout:
            return "Remote invocation timed out."
        case .resultNotFound:
            return "Result not found in response."
        case .networkFailed(let error):
            return "Network transport error: \(error.localizedDescription)"
        case .remoteInvocationFailed(let resonse):
            return "Remote actor invocation failed: \(resonse)"
        }
    }
    
    // 底层原始错误，用于调试
    var underlyingError: Error? {
        switch self {
        case .encodeFailed(let e), .decodeFailed(let e), .networkFailed(let e):
            return e
        default:
            return nil
        }
    }
}
