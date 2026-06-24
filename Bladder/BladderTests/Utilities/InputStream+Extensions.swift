//
//  InputStream+Extensions.swift
//  Bladder
//
//  Created by Sanny on 2026/5/28.
//
// 从 httpBodyStream 读取数据
import Foundation

extension InputStream {
    /// 读取流中所有数据
    var data: Data {
        var data = Data()
        open() // 打开流，否则无法读取
        
        let maxLength = 1024 // 每次最多读取 1024 字节
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: maxLength) // 缓冲区（内存空间），临时存放读取到的字节
        // 读取ing
        while hasBytesAvailable {
            // 从流中读取数据，放进 buffer
            let read = read(buffer, maxLength: maxLength) // 本次实际读到的字节数
            guard read > 0 else { break } // 读到 0 / 负数，表示数据读完 / 出错，退出
            data.append(buffer, count: read) // 把本次读取到的数据，追加到 data
        }
        
        buffer.deallocate() // 释放缓冲区内存，避免内存泄漏
        close() // 关闭流
        
        return data // 完整的 httpBody
    }
}
