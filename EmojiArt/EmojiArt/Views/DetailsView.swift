//
//  DetailsView.swift
//  EmojiArt
//
//  Created by Sanny on 2026/5/31.
//
//
/* ThumbImage 处已下载图片，此处呈现时，从本地获取图片
 注意：
 1. 以 sheet 呈现，可用resizable() + scaledToFill()
 2. 以 单独页面 呈现，用resizable() + frame(width:height:) + scaledToFill()，使用上面的会整体向右偏，需将 Image 设置 frame
 3. 以单独页面呈现，由于外层用 LazyVGrid，故每次都会重新获取，导致 ImageLoader.inMemoryAccessCount，ImageDatabase.onDiskAccessCounter 计数异常，每次跳转回该页面，计数累加当前页面的grid数，主页面无法有效显示，以0呈现
 */
import SwiftUI

struct DetailsView: View {
    @EnvironmentObject var imgLoader: ImageLoader
    
    let file: ImageFile
    @State var size: CGSize = .zero
    @State var image: UIImage?
    
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack {
                if let image = image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
//                        .frame(width: size.width, height: size.height)
                        .border(.blue)
                } else {
                    Text("No preview available")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .foregroundColor(.white)
                        .background(.black.opacity(0.8))
                }
            }
            
            VStack(alignment: .center, spacing: 10) {
                Text(file.name)
                    .font(.title.bold())
                    .fontDesign(.monospaced)
                    .foregroundStyle(.gray)
                    .minimumScaleFactor(0.2)
                    .lineLimit(2)
                
                Text("$\(file.price, specifier: "%.2f")")
                    .font(.title2.bold())
                    .fontDesign(.monospaced)
                    .foregroundStyle(.red)
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 20)
            .clipped()
        }
        .task {
            image = try? await ImageDatabase.shared.image(file.url) // 运行用
//            image = try? await imgLoader.image(file.url) // 预览用
        }
        .onGeometryChange(for: CGSize.self) { proxy in
            proxy.frame(in: .global).size
        } action: { newValue in
            size = newValue
        }
        .ignoresSafeArea()
    }
}

#Preview("iPhone 17 Pro") {
    DetailsView(file: AppConstants.Data.viewBearFace, size: CGSize(width: 402, height: 778))
        .environmentObject(ImageLoader())
}
#Preview("iPad 13 inch") {
    DetailsView(file: AppConstants.Data.viewBearFace, size: CGSize(width: 1032, height: 1376))
        .environmentObject(ImageLoader())
}
