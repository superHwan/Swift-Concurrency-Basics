//
//  ChatView.swift
//  Bladder
//
//  Created by Sanny on 2026/5/19.
//

import SwiftUI

struct ChatView: View {
    @EnvironmentObject var vm: BladderViewModel
    
    
    @State var bottomTrigger = false // 滑动到内容底
    
    // 异常
    @State private var isDisplayingError: Bool = false
    @State private var errorMessage: String = "" {
        didSet { // 每次修改后触发，表示有新异常
            isDisplayingError = true
        }
    }
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack {
            // 对话内容
            ScrollView {
                ScrollViewReader { proxy in
                    LazyVStack {
                        ForEach(vm.messages) { message in
                            BubbleView(currentUser: vm.userName, message: message)
                        }
                    }
                    .onAppear {
                        scrollToBottomWithAnimation(proxy: proxy)
                    }
                    .onChange(of: bottomTrigger, { oldValue, newValue in  // 唤起键盘后，滑动到内容底
                        scrollToBottomWithAnimation(proxy: proxy)
                    })
                    .onChange(of: vm.messages.count) { oldValue, newValue in // 增加新内容后，滑动到内容底
                        scrollToBottomWithAnimation(proxy: proxy)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            
            BottomInputBarView(bottomTrigger: $bottomTrigger,
                sendLocationAction: { // 发送位置
                Task {
                    do {
                        try await vm.shareLocation()
                    } catch is CancellationError {
                        
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            }, countdownAction: { str in // 倒计时
                Task {
                    do {
                        try await vm.countdown(to: str)
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            }, sendMessageAction: { str in
                Task {
                    do {
                        try await vm.say(str)
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            })
        }
        .alert("Error", isPresented: $isDisplayingError, actions: {
            Button("Close", role: .cancel) {
                dismiss()
            }
        }, message: {
            Text(errorMessage)
        })
        .task {
            do {
                try await vm.chat()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    private func scrollToBottomWithAnimation(proxy: ScrollViewProxy) {
        withAnimation(.linear) {
            if let last = vm.messages.last {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        }
    }
}

#Preview {
    ChatView()
        .environmentObject(BladderViewModel())
}
