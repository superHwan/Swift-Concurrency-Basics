//
//  ItemView.swift
//  EmojiArt
//
//  Created by Sanny on 2026/6/4.
//
// 尺寸计算来源：每行三个GridItem + 预留左右空白
import SwiftUI

struct ItemView: View {
    var file: ImageFile
    var size: CGSize
    @Binding var selected: ImageFile?
    
    
    var body: some View {
        VStack(alignment: .center) {
            Button {
                selected = file
            } label: {
                ThumbImage(file: file)
                    .frame(width: size.width / 3 * 0.75,
                           height: size.height / 3 * 0.75)
                    .clipped()
                    .padding(.horizontal, 2)
                    .padding(.vertical, 4)
            }
            
            Text(file.name)
                .lineLimit(1)
                .font(.title3.bold())
                .fontDesign(.rounded)
                .foregroundStyle(.gray)
                
            
            Text("$\(file.price, specifier: "%.2f")")
                .fontDesign(.rounded)
        }
    }
}

struct ItemView_Previews: PreviewProvider {
    static let columns: [GridItem] = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())]
    
    static let imageFeed: [ImageFile] = [AppConstants.Data.viewBearFace,
                                  AppConstants.Data.viewDogFace,
                                  AppConstants.Data.viewSBS,
                                  AppConstants.Data.viewTRAB,
                                  AppConstants.Data.viewFoxFace,
                                  AppConstants.Data.viewPC,]
    
    static var previews: some View {
        ScrollView {
            LazyVGrid(columns: columns) {
                ForEach(imageFeed) { image in
                    ItemView(file: image, size: CGSize(width: 402, height: 778), selected: .constant(AppConstants.Data.viewBearFace))
                }
            }
        }
        .environmentObject(ImageLoader())
    }
}
