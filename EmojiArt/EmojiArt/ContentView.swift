//
//  ContentView.swift
//  EmojiArt
//
//  Created by Sanny on 2026/5/31.
//

import SwiftUI

struct ContentView: View {
    @State var isVerified = false
    @EnvironmentObject var vm: EAViewModel
    
    var body: some View {
        VStack {
            if isVerified {
                EmojiListView()
            } else {
                LoadingView(isVerified: $isVerified)
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(EAViewModel())
        .environmentObject(ImageLoader())
}
