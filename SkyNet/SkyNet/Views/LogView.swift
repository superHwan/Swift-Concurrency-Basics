//
//  LogView.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/20.
//

import SwiftUI

struct LogView: View {
    @EnvironmentObject var model: SkyViewModel
    
    var body: some View {
        VStack {
            Spacer()
            ScrollView {
                ScrollViewReader { proxy in
                    logEntries(with: proxy)
                        .font(.caption)
                        .padding(.horizontal)
                }
            }
            .frame(maxWidth: .infinity)
            .overlay(alignment: .topTrailing) {
                clearButton
            }
            .padding(.horizontal)
        }
    }
    
    // 新增日志：自动下滑，显示最新日志
    private func logEntries(with proxy: ScrollViewProxy) -> some View {
        VStack {
            ForEach(0..<model.localTasksCompleted.count, id: \.self) {
                Text(model.localTasksCompleted[$0])
                    .foregroundStyle(.secondary)
            }
            .onChange(of: model.localTasksCompleted) { oldValue, newValue in
                proxy.scrollTo(newValue.count - 1, anchor: .bottom)
            }
        }
    }
    
    @ViewBuilder
    private var clearButton: some View {
        if !model.localTasksCompleted.isEmpty {
            Button {
                model.localTasksCompleted = []
            } label: {
                Image(systemName: "x.circle.fill")
            }

        }
    }
}

struct LogView_Previews: PreviewProvider {
    private static var previewModel: SkyViewModel = {
        let model = SkyViewModel(total: 20, localName: "Preview")
        model.localTasksCompleted = [
            "Task 1 Completed",
            "Task 2 Completed",
            "Task 3 Completed",
            "Task 4 Completed"
        ]
        return model
    }()
    
    static var previews: some View {
        VStack {
            Text("Title")
                .font(.largeTitle)
            
            LogView()
                .environmentObject(previewModel)
                .frame(height: 100)
        }
    }
}
