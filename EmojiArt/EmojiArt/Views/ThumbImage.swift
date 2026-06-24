//
//  ThumbImage.swift
//  EmojiArt
//
//  Created by Sanny on 2026/5/31.
//
// 从网络下载图片

import SwiftUI

struct ThumbImage: View {
    @EnvironmentObject var imgLoader: ImageLoader
    
    let file: ImageFile
    
    @State private var uiImage: UIImage = UIImage() // 获取后替换
    @State private var failedToLoad = false // 是否已从网络获取到图片
    
    @MainActor func updateImage(_ image: UIImage) {
        self.uiImage = image
    }
    
    var body: some View {
        Image(uiImage: uiImage)
            .resizable()
            .scaledToFit()
            .foregroundStyle(.gray)
            .overlay {
                if failedToLoad {
                    Image(systemName: "photo.badge.exclamationmark")
                        .resizable()
                        .scaledToFit()
                }
            }
            .task {
                // 获取图片
                guard let image = try? await ImageDatabase.shared.image(file.url) else {
                    failedToLoad = true
                    return
                }
                updateImage(image)
            }
    }
}

#Preview {
    ThumbImage(file: AppConstants.Data.viewBearFace)
        .environmentObject(ImageLoader())
}
