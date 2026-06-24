//
//  TickerView.swift
//  LittleJohn
//
//  Created by Sanny on 2026/4/30.
//

import SwiftUI

struct TickerView: View {
    @EnvironmentObject var vm: LJViewModel
    var selected: [String]
    
    // 网络请求相关
    @State private var isDisplayingError = false
    @State private var errorMessage = ""
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                List {
                    ForEach(vm.tickerSymbols, id: \.name) { stock in
                        HStack {
                            Text(stock.name)
                            Spacer()
                            Text("\(stock.value, specifier: "%.3f")")
                        }
                        .fontDesign(.monospaced)
                        .font(.title3)
                    }
                }
                .listStyle(.grouped)
            }
            .navigationTitle("Live Ticker")
            .task {
                do {
                    try await vm.startTicker(selected)
                } catch {
                    isDisplayingError.toggle()
                    errorMessage = error.localizedDescription
                }
            }
            .alert("Error", isPresented: $isDisplayingError) {
                Button(role: .close) { }
            } message: {
                Text(errorMessage)
            }
            .onChange(of: vm.tickerSymbols.count) { oldValue, newValue in
                if newValue == 0 {
                    dismiss() // 网络中断时，异常信息一闪而过
                }
            }
        }
    }
}

#Preview {
    TickerView(selected: ["BABA", "PDD"])
        .environmentObject(LJViewModel())
}
