//
//  EmojiListView.swift
//  EmojiArt
//
//  Created by Sanny on 2026/6/3.
//

import SwiftUI

struct EmojiListView: View {
    @EnvironmentObject var vm: EAViewModel
    
    @State private var selected: ImageFile?
    @State var isDisplayingPreview = false
    
    let columns: [GridItem] = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())]
    
    @State private var size: CGSize = .zero
    
    var body: some View {
        NavigationStack {
            VStack {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(vm.imageFeed) { imgFile in
                            ItemView(file: imgFile, size: size, selected: $selected)
                        }
                    }
                }
            }
            .navigationTitle("Emoji Art")
            .sheet(isPresented: $isDisplayingPreview) {
                if let selected {
                    DetailsView(file: selected)
                }
            }
            .onChange(of: selected, { oldValue, newValue in
                isDisplayingPreview = newValue != nil
            })
//            .navigationDestination(item: $selected) { _ in // 这种用法出现的异常请在 DetailsView 查看
//                if let selected {
//                    DetailsView(file: selected, size: size)
//                }
//            }
            .safeAreaBar(edge: .bottom) {
                CacheToolsView()
            }
        }
        .onGeometryChange(for: CGSize.self) { proxy in
            proxy.frame(in: .global).size
        } action: { newSize in
            size = newSize
        }
    }
}

#Preview {
    EmojiListView()
        .environmentObject(EAViewModel())
        .environmentObject(ImageLoader())
}
