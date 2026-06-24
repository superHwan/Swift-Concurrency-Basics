//
//  DownloadFilePreviewView.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/6.
//
// 下载完成时，文件的预览样式
import SwiftUI

struct DownloadFilePreviewView: View {
    let fileData: Data
    
    var body: some View {
        if let uiImage = UIImage(data: fileData) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(maxHeight: 200)
                
        } else {
            Text("No Preview!")
        }
    }
}
