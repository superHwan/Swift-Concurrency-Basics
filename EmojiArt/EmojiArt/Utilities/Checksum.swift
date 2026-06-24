//
//  Checksum.swift
//  EmojiArt
//
//  Created by Sanny on 2026/6/3.
//
// 模拟验证

enum Checksum {
    /// 验证 ImageFile 的 checksum 属性是否合理
    static func verify(_ checksum: String) async throws {
        let duration = Double.random(in: 0.5...2.5) // s
        try await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000)) // ns
    }
}
