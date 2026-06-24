//
//  ScanningView.swift
//  Sky
//
//  Created by Sanny on 2026/6/13.
//
import SwiftUI

struct ScanningView: View {
    @EnvironmentObject var model: SkyViewModel
    
    @State private var isScanning = false
    
    // 用于呈现扫描后的信息
    @State private var isDisplayingMessage = false
    @State private var message: String = "" {
        didSet {
            isDisplayingMessage.toggle()
        }
    }
    
    // 用于呈现扫描异常
    @State private var isDisplayingErrorMessage = false
    @State private var errorMessage: String = "" {
        didSet {
            isDisplayingErrorMessage.toggle()
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                TitleView()
                
                ScanProgressView(scheduled: $model.scheduled,
                                 countPerSecond: $model.countPerSecond,
                                 completed: $model.completed,
                                 total: model.total)
                
                Button {
                    Task {
                        // 扫描开始
                        isScanning = true
                        do {
                            let startT = Date()
                            try await model.runAllTasksWithError()
                            
                            let duration = Date().timeIntervalSince(startT)
                            
                            message = String(format: "Finished %d scans in %.2f seconds", model.total, duration)
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                        
                        // 扫描结束
                        isScanning = false
                    }
                } label: {
                    HStack(spacing: 5) {
                        if isScanning { ProgressView() }
                        Text("Engage systems")
                    }
                }
                .buttonStyle(.bordered)
                .disabled(isScanning)
            }
            .toolbar {
                if model.isConnected { // 其他设备连接本地网络 + 打开 app
                    Menu { // 除本机外，其他在线设备
                        ForEach(model.actorSystem.connectedActors, id: \.self) {
                            Text($0)
                        }
                    } label: {
                        Image(systemName: "link.circle")
                    }
                }
            }
        }
        .overlay(alignment: .bottom) {
            LogView()
                .frame(height: 100)
                .padding(.bottom, 10)
        }
        .alert("Message", isPresented: $isDisplayingMessage) {
            Button("Close", role: .cancel) { }
        } message: {
            Text(message)
        }
    }
}

#Preview {
    ScanningView()
        .environmentObject(SkyViewModel(total: 20, localName: UIDevice.current.name))
}
