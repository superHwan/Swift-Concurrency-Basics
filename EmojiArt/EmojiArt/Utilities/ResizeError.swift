//
//  ResizeError.swift
//  EmojiArt
//
//  Created by Sanny on 2026/6/2.
//
import Foundation

enum ResizeError: Error, LocalizedError {
    /// 创建 UIImage 失败
    case uiImageCreationError
    /// 获取 cgImage 或 colorSpace 失败
    case invalidImageOrColorSpace
    /// vImage 创建 CGImage 失败
    case failedToCreateImageWithVImage
    
    var errorDescription: String? {
        switch self {
        case .uiImageCreationError:
            return "图片创建失败，数据无效"
        case .invalidImageOrColorSpace:
            return "图片无效或不支持的颜色空间"
        case .failedToCreateImageWithVImage:
            return "vImage 处理后无法生成有效图片，即图片缩放失败"
        }
    }
}
