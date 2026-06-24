//
//  FileDownloadView.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/6.
//
// 文件下载视图: 下载内容的细节（DownloadFileDetailView）+ 进度视图 + 下载完成的文件预览图（DownloadFilePreviewView）
// ⚠️：预览时，此界面不可使用下载功能，如需下载，请到父视图
import SwiftUI
import Combine

struct FileDownloadView: View {
    @EnvironmentObject var vm: SSViewModel
    
    var file: DownloadFile
    @State var isDownloading = 0 // 下载状态：0-未下载，1-正在下载，2-下载完成
    @State private var fileData: Data?
    
    // 下载异常
    @State private var isDisplayingError = false
    @State private var errorMessage = ""
    
    // 取消下载
    // 持有正在进行的下载任务，便于取消
    @State var downloadTask: Task<Void, Error>? {
        didSet {
            // 有新的下载任务，取消已有的下载计时任务
            timeTask?.cancel()
            // 有新增下载，则记录
            guard isDownloading == 1 else { return }
            let startTime = Date().timeIntervalSince1970
            let timeSequence = Timer.publish(every: 1, tolerance: 1, on: .main, in: .common).autoconnect()
                .map { date -> String in
                    let duration =  Int(Date().timeIntervalSince1970 - startTime)
                    return "\(duration)s"
                }
                .values // AsyncPublisher
            
            timeTask = Task {
                for await duration in timeSequence {
                    self.duration = duration
                }
            }
        }
    }
    
    // 下载时长
    @State private var duration = ""
    @State var timeTask: Task<Void, Error>?
    
    var body: some View {
        NavigationStack {
            List {
                DownloadFileDetailView(file: file, isDownloading: $isDownloading) {
                    // 下载
                    Task {
                        do {
                            fileData = try await vm.dowload(file: file)
                        } catch {
                            self.isDisplayingError.toggle()
                            self.errorMessage = error.localizedDescription
                        }
                    }
                } downloadWithUpdatesAction: {
                    // Download a file with UI progress updates.
                    downloadTask =
                    Task {
                        do {
                            try await SSViewModel.$supportsPartialDownloads.withValue(file.name.hasSuffix(".jpeg")) {
                                // supportingPartialDownloads 仅在此有效
                                fileData = try await vm.downloadWithProgress(file: file)
                            }
                        } catch {
                            self.isDisplayingError.toggle()
                            self.errorMessage = error.localizedDescription
                        }
                    }
                } downloadMultipleActions: {
                    // Download a file in multiple concurrent parts.
                    Task {
                        do {
                            fileData = try await vm.multiDownloadWithProgress(file: file)
                        } catch {
                            self.isDisplayingError.toggle()
                            self.errorMessage = error.localizedDescription
                        }
                    }
                }
                
                Section("Downloads") {
                    if isDownloading != 0 {
                        DownloadsProgressView(downloads: vm.downloads)
                    }
                    
                    if !duration.isEmpty {
                        Text("Duration: \(duration)")
                    }
                }
                
                Section("Preview") {
                    if let fileData,
                       isDownloading != 0 {
                        DownloadFilePreviewView(fileData: fileData)
                    }
                }
                
            }
            .navigationTitle("DOWNLOAD")
            .alert("Error", isPresented: $isDisplayingError) {
                Button(role: .close) { // 下载失败
                    isDownloading = 0
                }
            } message: {
                Text(errorMessage)
            }
            .toolbar {
                Button("Cancel All") { // 中断下载
                    fileData = nil
                    vm.reset()
                    isDownloading = 0
                    
                    vm.stopDownloads = true
                    timeTask?.cancel() // 中断下载导致计时结束
                }
                .disabled(vm.downloads.isEmpty)
            }
            .onDisappear { // 终止当前项目的下载
                fileData = nil
                vm.reset()
                isDownloading = 0
                downloadTask?.cancel()
            }
            .onChange(of: fileData) { oldValue, newValue in
                // 下载完成
                if newValue != nil {
                    isDownloading = 2
                    timeTask?.cancel() // 下载完成，不用再计时
                }
            }
        }
    }
}

#Preview("NotDownloable") {
    FileDownloadView(file: AppConstants.Data.viewDownloadFile)
        .environmentObject(SSViewModel())
}
