//
//  BladderError.swift
//  Bladder
//
//  Created by Sanny on 2026/5/18.
//
import Foundation

enum BladderError: Error {
    case invalidURL
    case networkError
    case invalidResponse(status: String?, message: String?)
    case modelCreationError(reason: String?)
    case unexpectedError(error: Error, message: String?)
    case unknown(message: String?)
}

extension BladderError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return NSLocalizedString("invalid_url",
                                     value: "The request url is invalid. Please check it again.",
                                     comment: "URL 字符串无法转换为有效的 URL。")
        case .networkError:
            return NSLocalizedString("network_error",
                                     value: "Network connect failed. Please check your network settings.",
                                     comment: "客户端网络层通用错误：断网、超时、SSL 错误、系统网络权限等")
        case .invalidResponse(let status, let message):
            let baseMessage = NSLocalizedString("invalid_response",
                                                value: "Server returned invalid data (status: %@).",
                                                comment: "无效响应提示")
            let statusCodeStr = status?.description ?? "unknown"
            let fullMessage = String(format: baseMessage, statusCodeStr)
            
            return message.flatMap { "\(fullMessage) Details: \($0)"} ?? fullMessage
        case .modelCreationError(let reason):
            let baseMessage = NSLocalizedString("model_creation_error",
                                                value: "Failed to create a new Stock object.",
                                                comment: "Stock 实例化失败。")
            return reason.flatMap { "\(baseMessage) Details: \($0)"} ?? baseMessage
        case .unexpectedError(let error, let message):
            let baseMessage = NSLocalizedString("unexpected_error",
                                                value: "An unexpected error occurred. Please try again later",
                                                comment: "未知异常")
            
            #if DEBUG
            return "\(baseMessage) Debug Info: \(error)"
            #else
            return baseMessage
            #endif
        case .unknown(message: let message):
            let baseMessage = NSLocalizedString("unknown",
                                                value: "It encountered an error that it can't interpret.",
                                                comment: "自定义的未知异常")
            return message.flatMap{ "\(baseMessage) Details: \($0)"} ?? baseMessage
        }
    }
}
