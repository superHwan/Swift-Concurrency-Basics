//
//  BottomInputBarView.swift
//  Bladder
//
//  Created by Sanny on 2026/5/20.
//
import SwiftUI

struct BottomInputBarView: View {
    // TextField 相关
    @State private var newMessage: String = ""
    // 唤起键盘时，对应的操作
    @FocusState private var isFocused: Bool
    @Binding var bottomTrigger: Bool // 滑动到内容底
    
    
    let sendLocationAction: () -> Void
    let countdownAction: (String) -> Void
    let sendMessageAction: (String) -> Void
    
    var body: some View {
        HStack {
            Button { // 发送位置
                sendLocationAction()
                isFocused = false
            } label: {
                Image(systemName: "location.circle.fill")
            }
            
            Button { // 倒计时
                countdownAction(newMessage)
                newMessage = ""
                isFocused = false
            } label: {
                Image(systemName: "timer")
            }
            
            TextField("Message", text: $newMessage)
                .textFieldStyle(.roundedBorder)
                .focused($isFocused)
                .onSubmit {
//                    isFocused = true
                    scrollToBottom()
                }
                .onChange(of: isFocused) { oldValue, newValue in
                    if newValue {
                        scrollToBottom()
                    }
                }
            
            Button { // 发送
                sendMessageAction(newMessage)
                newMessage = ""
                isFocused = false
            } label: {
                Image(systemName: "arrowshape.up.circle.fill")
            }
            .disabled(newMessage.isEmpty)
        }
        .font(.title2)
        .padding(10)
        .background(Color(.systemGray6))
        .onAppear {
            isFocused = true
        }
    }
    
    private func scrollToBottom() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            bottomTrigger.toggle()
        }
    }
}

#Preview {
    BottomInputBarView(bottomTrigger: .constant(false)) {
        print("Send Location")
    } countdownAction: { str in
        print("Count Down")
    } sendMessageAction: { str in
        print("Send \(str) to Server")
    }
}
