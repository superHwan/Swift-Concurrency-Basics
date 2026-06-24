//
//  Utility.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/6.
//
import Foundation

// 文件大小单位：B -> MB
let sizeFormatter: ByteCountFormatter = {
   let formatter = ByteCountFormatter()
    formatter.allowedUnits = [.useMB] // 指定单位
    return formatter
}()
