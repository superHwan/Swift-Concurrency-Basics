//
//  NSImage+Extensions.swift
//  VprServer
//
//  Created by Sanny on 2026/5/29.
//

import AppKit
extension NSImage {
    // NSImage(size:flipped:drawingHandler:)
    // MARK: 取代 lockFocus() 与 unlockFocus()
    /// 线程安全地绘制渐变
    convenience init?(gradientColors: [NSColor], imageSize: NSSize, includeDate: Bool = true) {
        guard let gradient = NSGradient(colors: gradientColors) else { return nil }
        
        self.init(size: imageSize, flipped: false) { rect in
            // 绘制渐变
            let path = NSBezierPath(rect: rect)
            gradient.draw(in: path, angle: 0.0)
            
            if includeDate {
                // 日期格式
                let formatter = DateFormatter()
                formatter.dateStyle = .medium
                formatter.timeStyle = .medium
                // 日期样式
                NSString(string: formatter.string(from: Date()))
                    .draw(at: .zero,
                          withAttributes:
                            [NSAttributedString.Key.font : NSFont.systemFont(ofSize: 48),
                             NSAttributedString.Key.foregroundColor : NSColor.white])
                
            }
            return true // 只要执行绘制，就 true。除非没绘制，且要告知系统该图无效，就 false
        }
    }
    
    /// 线性安全地绘制渐变，并在上层绘制指定 emoji。如果创建渐变失败，则使用白色背景
    convenience init(gradientColors: [NSColor], imageSize: NSSize, emoji: String, emojiPlace: NSPoint) {
        let gradient = NSGradient(colors: gradientColors)
        
        self.init(size: imageSize, flipped: false) { rect in
            let path = NSBezierPath(rect: rect)
            // 绘制背景
            if let gradient { // 渐变背景
                gradient.draw(in: rect, angle: 0.0)
            } else { // 白色背景
                NSColor.white.setFill()
                path.fill()
            }
            
            (emoji as NSString).draw(at: emojiPlace, withAttributes: [NSAttributedString.Key.font : NSFont.boldSystemFont(ofSize: 200)])
            
            return true // 只要执行绘制，就 true。除非没绘制，且要告知系统该图无效，就 false
        }
        
        
    }
    
}
