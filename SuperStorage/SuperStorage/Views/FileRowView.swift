//
//  FileRowView.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/6.
//
// 单个文件样式
import SwiftUI

struct FileRowView: View {
    let file: DownloadFile
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                Text(file.name)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.gray)
            }
            .font(.title3)
            
            HStack(alignment: .top, spacing: 15) {
                Image(systemName: "photo")
                Text(file.mbSize)
                Text(file.date, format: .dateTime)
            }
            .foregroundStyle(.black)
        }
    }
}

#Preview {
    FileRowView(file: AppConstants.Data.viewDownloadFile)
}
