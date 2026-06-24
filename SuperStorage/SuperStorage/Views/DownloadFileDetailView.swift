//
//  DownloadFileDetailView.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/6.
//
// 待下载文件的细节内容
import SwiftUI

struct DownloadFileDetailView: View {
    var file: DownloadFile
    @Binding var isDownloading: Int
    
    let downloadSingleAction: () -> Void
    let downloadWithUpdatesAction: () -> Void
    let downloadMultipleActions: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            
            HStack {
                // 根据下载状态，展示不同信息
                if isDownloading == 1 { // 下载中
                    ProgressView()
                } else if isDownloading == 0 { // 未下载
                    Image(systemName: "arrow.down.circle")
                } else { // 下载完成
                    Image(systemName: "eye.fill")
                }
                
                // 待下载文件名
                Text(file.name)
                    .font(.title3)
            }
            
            Text(file.mbSize)
                .foregroundStyle(.indigo)
            
            if isDownloading == 0 {
                VStack(alignment: .leading, spacing: 10) {
                    
                    HStack {
                        Button {
                            isDownloading = 1 // 下载中
                            downloadSingleAction()
                        } label: {
                            HStack {
                                Image(systemName: "arrow.down.document")
                                    .font(.title)
                                Text("Silver")
                                    .foregroundStyle(.black)
                                    .font(.title3)
                            }
                        }
                        .grayBackgroundStyle()
                        
                        
                        Button {
                            isDownloading = 1 // 下载中
                            downloadWithUpdatesAction()
                        } label: {
                            HStack {
                                Image(systemName: "arrow.down.app")
                                    .font(.title)
                                Text("Gold")
                                    .foregroundStyle(.black)
                                    .font(.title3)
                            }
                        }
                        .grayBackgroundStyle()
                    }
                    .buttonStyle(.borderless)
                    
                    Button {
                        isDownloading = 1 // 下载中
                        downloadMultipleActions()
                    } label: {
                        HStack {
                            Image(systemName: "icloud.square.fill")
                                .foregroundStyle(
                                    LinearGradient(colors: [.white, .cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing),
                                        .white)
                                .font(.title)
                            Text("Cloud 9")
                                .foregroundStyle(.black)
                                .font(.title3)
                        }
                    }
                    .grayBackgroundStyle()
                    .buttonStyle(.borderless)
                }
            }
        }
    }
}

#Preview("downloading") {
    DownloadFileDetailView(file: AppConstants.Data.viewDownloadFile, isDownloading: .constant(1)) {
        print("single action")
    } downloadWithUpdatesAction: {
        print("updates action")
    } downloadMultipleActions: {
        print("multiple action")
    }
}

#Preview("waitfordownload") {
    DownloadFileDetailView(file: AppConstants.Data.viewDownloadFile, isDownloading: .constant(0)) {
        print("single action")
    } downloadWithUpdatesAction: {
        print("updates action")
    } downloadMultipleActions: {
        print("multiple action")
    }
}

#Preview("downloaded") {
    DownloadFileDetailView(file: AppConstants.Data.viewDownloadFile, isDownloading: .constant(2)) {
        print("single action")
    } downloadWithUpdatesAction: {
        print("updates action")
    } downloadMultipleActions: {
        print("multiple action")
    }
}
