//
//  ImageError.swift
//  VprServer
//
//  Created by Sanny on 2026/5/29.
//
import Foundation


enum ImageError: Error {
    case tiffCreationError
    case jpegCreationError
    case pngCreationError
}

extension ImageError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .tiffCreationError:
            return NSLocalizedString("tiff_creation_error",
                                     value: "Failed to create a tiff image.",
                                     comment: "创建 tiff 格式的图像失败。")
        case .jpegCreationError:
            return NSLocalizedString("jpeg_creation_error",
                                     value: "Failed to create a jpeg image.",
                                     comment: "创建 jpeg 格式的图像失败。")
        case .pngCreationError:
            return NSLocalizedString("png_creation_error",
                                     value: "Failed to create a png image.",
                                     comment: "创建 png 格式的图像失败。")
        }
    }
}
