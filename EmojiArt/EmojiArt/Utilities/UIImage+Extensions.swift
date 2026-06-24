//
//  UIImage+Extensions.swift
//  EmojiArt
//
//  Created by Sanny on 2026/6/2.
//
// 问题：对于 data 转 UIImage 再缩放，由于丢失 scale 缩放导致图片模糊
import UIKit
import Accelerate

extension UIImage {
    /// 缩放，默认使用等比例且可能留白的形式。（只能在有原图时使用）
    func scaled(to size: CGSize, isStretched: Bool = false, isFit: Bool = true) throws -> UIImage {
        // 已为目标尺寸，则不处理
        guard self.size != size else { return self }
        
        // 图片据目标尺寸与自身尺寸比例调整后，自身新尺寸
        let scaledSize = self.size.resize(to: size, isStretched: isStretched, isFit: isFit)
        
        // 缩放后图片在目标尺寸画布中的位置与大小 - 居中位置，缩放后的大小
        let scaledRect = CGRect(x: (size.width / scaledSize.width) / 2.0,
                                y: (size.height / scaledSize.height) / 2.0,
                                width: scaledSize.width,
                                height: scaledSize.height)
        
        // 图形渲染器（画布），大小为目标大小
        let renderer = UIGraphicsImageRenderer(size: size)
        // 执行渲染（绘图）
        let resizedImage = renderer.image { (context) in
            draw(in: scaledRect)
        }
        
        return resizedImage
    }

    
    /// 使用 vImage 和 unsafe 指针
    static func resizeWithvImage(_ data: Data, to size: CGSize) throws -> Self {
        guard let cgImage = UIImage(data: data)?.cgImage,
              let colorSpace = cgImage.colorSpace else {
            throw ResizeError.invalidImageOrColorSpace
        }
        
        var format = vImage_CGImageFormat(
            bitsPerComponent: UInt32(cgImage.bitsPerComponent),
            bitsPerPixel: UInt32(cgImage.bitsPerPixel),
            colorSpace: Unmanaged.passRetained(colorSpace),
            bitmapInfo: cgImage.bitmapInfo,
            version: 0,
            decode: nil,
            renderingIntent: cgImage.renderingIntent
        )
        
        var buffer = vImage_Buffer()
        vImageBuffer_InitWithCGImage(&buffer, &format, nil, cgImage, vImage_Flags(kvImageNoFlags))
        
        var destinationBuffer = try vImage_Buffer(width: Int(200), height: Int(200), bitsPerPixel: format.bitsPerPixel)
        
        defer { destinationBuffer.free() }
        
        _ = withUnsafePointer(to: buffer, { sourcePointer in
            vImageScale_ARGB8888(sourcePointer, &destinationBuffer, nil, vImage_Flags(kvImageNoFlags))
        })
        
        let destinationCGImage = vImageCreateCGImageFromBuffer(&buffer, &format, nil, nil, vImage_Flags(kvImageNoFlags), nil)
        
        guard let destinationCGImage else {
            throw ResizeError.failedToCreateImageWithVImage
        }
        
        return Self(cgImage: destinationCGImage.takeRetainedValue())
    }
    
    /// 等比例，不裁剪
    static func resizedImageWithImageIO(_ data: Data, to size: CGSize) throws -> UIImage {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            throw NSError(domain: "ImageIO", code: -1, userInfo: [NSLocalizedDescriptionKey : "无法创建图像源"])
        }
        
        let options: [CFString : Any] = [
            kCGImageSourceThumbnailMaxPixelSize: max(size.width, size.height), // 最大像素限制，保证呈现最大边
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldAllowFloat: true,
            kCGImageSourceCreateThumbnailWithTransform: true
        ]
        
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            throw NSError(domain: "ImageIO", code: -2, userInfo: [NSLocalizedDescriptionKey: "无法生成缩略图"])
        }
        
        return UIImage(cgImage: cgImage)
    }
}

extension CGSize {
    /// 缩放模式
    /// - Parameters:
    ///   - targetSize: 目标尺寸
    ///   - isStretched: 是否拉伸，true - 不保持纵横比；false - 保持纵横比
    ///   - isFit: 是否完整显示图片，true - min 比率，短/长边完全显示；false - max 比率，短边完全显示
    /// - Returns: 调整后的尺寸
    func resize(to targetSize: CGSize, isStretched: Bool, isFit: Bool) -> CGSize {
        let widthRatio = targetSize.width / self.width
        let heightRatio = targetSize.height / self.height
        
        // 不等比例缩放，拉伸填满
        if isStretched {
            return CGSize(width: self.width * widthRatio, height: self.height * heightRatio)
        }
        
        // 等比例缩放
        let ratio = isFit ?
        min(widthRatio, heightRatio)
        : max(widthRatio, heightRatio)
        
        return CGSize(width: self.width * ratio, height: self.height * ratio)
    }
}
