//
//  CacheToolsView.swift
//  EmojiArt
//
//  Created by Sanny on 2026/6/8.
//
// 缓存工具栏
// 获取 disk 和 memory 的流应为并行，而不是串行，故分开 task
import SwiftUI

struct CacheToolsView: View {
    @EnvironmentObject var vm: EAViewModel
    
    @State private var diskAssetsCount: Int = 0
    @State private var memoryAssetsCount: Int = 0
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Button { // 清除磁盘缓存
                Task {
                    await ImageDatabase.shared.clear()
                }
            } label: {
                Image(systemName: "folder.badge.minus")
            }
            
            Button { // 清除内存缓存
                Task {
                    await ImageDatabase.shared.clearInMemoryAssets()
                    try await vm.loadImages() // 重新加载图片
                }
            } label: {
                Image(systemName: "square.3.layers.3d.slash")
            }
            
            Spacer()
            
            Text("Access: \(diskAssetsCount) from disk, \(memoryAssetsCount) in memory")
        }
        .padding(10)
        .task {
            // 获取内存数据数量累积流
            guard let memoryAccessStream = ImageDatabase.shared.imageLoader.inMemoryAccess else {
                return
            }
            for await count in memoryAccessStream {
                memoryAssetsCount = count
            }
        }
        .task {
            // 获得磁盘数据数量累积流
            guard let diskAccessStream = ImageDatabase.shared.onDiskAccess else {
                return
            }
            for await diskCount in diskAccessStream {
                diskAssetsCount = diskCount
            }
        }
    }
}

#Preview {
    CacheToolsView()
        .environmentObject(EAViewModel())
}
