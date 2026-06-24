//
//  Utility.swift
//  Sky
//
//  Created by Sanny on 2026/6/15.
//

import Foundation

func printCurrentThread(tag: String) {
    let thread = Thread.current
    print("[\(tag)] 线程ID：\(thread.hashValue) | 是否为主线程：\(thread.isMainThread)")
}
