//
//  Notification+Extensions.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/20.
//

import Foundation

extension Notification.Name {
//    static let response = Notification.Name("response")
    static let connected = Notification.Name("connected")
//    static let disconnected = Notification.Name("disconnected")
    
    static let localTaskUpdate = Notification.Name("localTaskUpdate")
}

extension Notification {
    static let taskStatusKey = "taskStatus"
    
    var taskStatus: String {
        get {
            userInfo?[Self.taskStatusKey] as? String ?? "No Status"
        }
        
        set {
            if userInfo == nil {
                userInfo = [:]
            }
            userInfo?[Self.taskStatusKey] = newValue
        }
    }
}
