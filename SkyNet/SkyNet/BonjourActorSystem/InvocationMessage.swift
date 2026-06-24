//
//  InvocationMessage.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/18.
//

import Foundation

struct InvocationMessage: Codable {
    var id = UUID()
    var callSignature = ""
    var arguments: [Data] = []
    var errorType = ""
    var returnType = ""
    
    static func typeWithName(_ name: String) -> Any.Type? {
        switch name {
        case "Swift.Int": return Int.self
        case "Foundation.Data": return Data.self
        default: return  nil
        }
    }
}
