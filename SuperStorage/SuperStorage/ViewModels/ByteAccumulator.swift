//
//  ByteAccumulator.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/13.
//
// 每次收集一定量的字节，最多收集 20 次，把收集到的字节存储到数组里，实现简易分组下载
import Foundation

struct ByteAccumulator: CustomStringConvertible {
    /// 下一个待下载字节的索引位，即已下载到的索引位，最大值为 size
    private var offset: Int = 0
    /// 当前下载组累积下载的字节数
    private var counter: Int = -1
    /// 文件名
    private var name: String
    /// 文件大小
    private var size: Int
    /// 文件数据分 20 组后，每组包含的字节数
    private var chunkCount: Int
    /// 记录文件已下载的字节
    private var bytes: [UInt8]
    /// 已下载的文件数据
    var data: Data { Data(bytes[0..<offset]) }
    /// 单组的字节下载完成情况：true-该组已下载完
    var isBatchCompleted: Bool {
        counter >= chunkCount
    }
    /// 下载进度
    var progress: Double {
        Double(offset) / Double(size)
    }
    /// 实例的描述: 文件名 + 当前大小
    var description: String {
        "\(name) \(sizeFormatter.string(fromByteCount: Int64(offset)))"
    }
    
    init(name: String, size: Int) {
        self.name = name
        self.size = size
        self.chunkCount = max(Int( Double(size) / 20 ), 1)
        self.bytes = [UInt8](repeating: 0, count: size)
    }
    
    /// 将传入字节添加到数组，实现下载
    mutating func append(_ byte: UInt8) {
        bytes[offset] = byte
        // 更新
        offset += 1
        counter += 1
    }
    
    /// 检查是否全部下载完成
    mutating func checkCompleted() -> Bool {
        defer { counter = 0 } // 退出时，重置为 0；如果不能通过append(_:) 修改 counter，表示无新字节，即已完成下载
//        print("当前下载大小：\(offset)")
        return counter == 0
    }
}
