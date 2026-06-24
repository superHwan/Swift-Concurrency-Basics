//
//  LoadingView.swift
//  EmojiArt
//
//  Created by Sanny on 2026/6/3.
//
import SwiftUI
import Combine

struct LoadingView: View {
    @EnvironmentObject var vm: EAViewModel
    @Binding var isVerified: Bool
    // 进度
    @State private var progress: Double = 0.0
    
    // 获取/验证异常
    @State private var isDisplayingError: Bool = false
    @State private var errorMessage: String = "" {
        didSet {
            isDisplayingError = true
        }
    }
    
    // 更新进度用计时器
    private let timer = Timer.publish(every: 0.2, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack {
            ProgressView(value: progress) {
                Text("Verifing Feed")
                    .font(.title)
                    .fontDesign(.monospaced)
            }
            .tint(.green)
            
            if !vm.imageFeed.isEmpty {
                Text("\(Int((progress * 100)))%")
                    .font(.subheadline)
                    .foregroundStyle(.gray)
            }
            
        }
        .padding(.horizontal, 10)
        .task {
            guard vm.imageFeed.isEmpty else { // 未获取未验证
                return
            }
            do {
                // 串行：先获取，再验证
                try await ImageDatabase.shared.setUp() // 连接到持久层
                try await vm.loadImages()
                try await vm.verifiedImages()
                isVerified.toggle()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        .alert("Error", isPresented: $isDisplayingError) {
            Button(role: .close) { }
        } message: {
            Text(errorMessage)
        }
        .onReceive(timer) { _ in // 订阅计时器
            guard !vm.imageFeed.isEmpty else { // 无元素需验证
                return
            }
            // 每 0.2s 更新验证进度
            Task {
                progress = await Double(vm.verifiedCount) / Double(vm.imageFeed.count)
            }
        }
    }
}

#Preview {
    LoadingView(isVerified: .constant(true))
        .environmentObject(EAViewModel())
}
