//
//  DownloadsProgressView.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/6.
//
// 只要添加下载，就呈现下载列表中仍在下载的内容
import SwiftUI

struct DownloadsProgressView: View {
    var downloads: [DownloadFileInfo]
    
    var body: some View {
        ForEach(downloads) { file in
            VStack(alignment: .leading) {
                Text(file.name)
                ProgressView(value: file.progress)
            }
        }
    }
}

#Preview {
    DownloadsProgressView(downloads:
                            [AppConstants.Data.viewDFI0Percent, AppConstants.Data.viewDFI75Percent,
                             AppConstants.Data.viewDFI100Percent])
}
