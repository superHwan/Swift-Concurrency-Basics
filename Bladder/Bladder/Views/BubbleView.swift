//
//  BubbleView.swift
//  Bladder
//
//  Created by Sanny on 2026/5/19.
//
import SwiftUI

struct BubbleView: View {
    let currentUser: String
    let message: Message
    private var isLocalUser: Bool { // 本地用户
        guard let userName = message.user else {
            return false // 系统
        }
        if userName == currentUser {
            return true // 本地用户
        }
        return false  // 其他用户
    }
    private var isSystemUser: Bool { // 系统消息
        if message.user != nil {
            return false
        }
        return true
    }
    
    // 当前用户 - 消息框位于右侧；其他用户 - 消息框位于左侧；系统 - 消息框位于中间
    var body: some View {
        HStack {
            if isLocalUser {
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 10) {
                if let user = message.user, !isLocalUser { // 非当前用户
                    Text(user)
                }
                
                Text(message.message)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isLocalUser ? Color("LightPink") : (isSystemUser ? .clear : Color("DarkGreen")))
                    )
            }
            
            if !isLocalUser && !isSystemUser {
                Spacer()
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity)
    }
}

#Preview("User") {
    BubbleView(currentUser: "Sanny", message: Message(message: "Sanny Connected"))
    BubbleView(currentUser: "Sanny", message: Message(id: UUID(), user: "Sanny", message: "Sanny Message 1", date: Date()))
    BubbleView(currentUser: "Sanny", message: Message(id: UUID(), user: "Sanny", message: "Sanny Message 2", date: Date()))
}

#Preview("Server") {
    BubbleView(currentUser: "Sanny", message: Message(id: UUID(), user: "John", message: "John Message 1", date: Date()))
    BubbleView(currentUser: "Sanny", message: Message(id: UUID(), user: "John", message: "John Message 1", date: Date()))
    BubbleView(currentUser: "Sanny", message: Message(id: UUID(), user: "Sanny", message: "Sanny Message 2", date: Date()))
}
