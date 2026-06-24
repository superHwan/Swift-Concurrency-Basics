//
//  ContentView.swift
//  LittleJohn
//
//  Created by Sanny on 2026/4/25.
//
// 由于从网络请求 stock 的数据，据其创建

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var vm: LJViewModel
    @State private var selected: Set<String> = [] // 快速查找
    
    @State private var symbols: [String] = [] // 网络获取的返回值
    @State private var isDisplayingLive = false // 跳转到 Live 视图
    
    @State private var isDisplayingError = false // 网络请求/解码过程异常
    @State private var errorMessage: String = "" // 异常信息
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading) {
                List(symbols, id: \.self) { stock in
                    StockRowView(stock: stock, selected: $selected)
                }
            }
            .navigationTitle("Little John")
            .toolbar {
                Button("Live ticker") {
                    isDisplayingLive.toggle()
                }
            }
            .navigationDestination(isPresented: $isDisplayingLive) {
                TickerView(selected: Array(selected).sorted())
            }
            .task {
                if !symbols.isEmpty { return } // 已获取
                do {
                    symbols = try await vm.availableSymbols()
                } catch {
                    isDisplayingError.toggle()
                    errorMessage = error.localizedDescription
                }
            }
            .alert("Error", isPresented: $isDisplayingError) {
                Button(role: .close) {
                    isDisplayingError.toggle()
                }
            } message: {
                Text(errorMessage)
            }

        }
    }
}

#Preview {
    ContentView()
        .environmentObject(LJViewModel())
}
