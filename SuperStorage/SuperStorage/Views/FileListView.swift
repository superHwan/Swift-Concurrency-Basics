//
//  FileListView.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/6.
//
// 服务器中可下载的文件列表
// FileRowView 组成 + 跳转到 FileDownloadView
import SwiftUI

struct FileListView: View {
    @EnvironmentObject var vm: SSViewModel
    @State private var downloadableFiles: [DownloadFile] = []
    @State private var status = ""
    
    // 跳转下载页面
    @State private var selected: DownloadFile = AppConstants.Data.emptyDownloadFile {
        didSet { // 设新值后调用，可放在 Button
            isDisplayingDownloadView = true
        }
    }
    @State private var isDisplayingDownloadView = false
    
    // 从服务器请求数据异常
    @State private var isDisplayingError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationStack {
            VStack {
                List {
                    if downloadableFiles.isEmpty {
                        ProgressView()
                    }
                    
                    Section {
                        ForEach(downloadableFiles) { file in
                            Button {
                                selected = file
                            } label: {
                                FileRowView(file: file)
                            }
                        }
                    } footer: {
                        Text(status)
                    }
                }
            }
            .navigationTitle("SuperStorage")
            .task {
                // 已获取过数据
                if !downloadableFiles.isEmpty { return }
                
                do {
                    async let files = vm.availableFiles()
                    async let status = vm.status()
                    let (filesResult, statusResult) = try await (files, status)
                    
                    self.downloadableFiles = filesResult
                    self.status = statusResult
                } catch {
                    self.isDisplayingError.toggle()
                    self.errorMessage = error.localizedDescription
                }
            }
            .alert("Error", isPresented: $isDisplayingError) {
                Button(role: .close) { }
            } message: {
                Text(errorMessage)
            }
            .navigationDestination(isPresented: $isDisplayingDownloadView) {
                FileDownloadView(file: selected)
            }
        }
    }
}

#Preview {
    FileListView()
        .environmentObject(SSViewModel())
}
