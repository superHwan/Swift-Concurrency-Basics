//
//  URLRequest+Extensions.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/8.
//
import Foundation

extension URLRequest {
    /// 发起范围请求（partial request）：从 offset 开始，读取指定长度 length
    init(url: URL, offset: Int, length: Int) {
        self.init(url: url)
        setValue("bytes=\(offset)-\(offset + length - 1)", forHTTPHeaderField: "Range")
    }
}
