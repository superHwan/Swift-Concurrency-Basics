//
//  EmojiArtApp.swift
//  EmojiArt
//
//  Created by Sanny on 2026/5/31.
//

import SwiftUI

@main
struct EmojiArtApp: App {
    @StateObject private var vm = EAViewModel()
    @StateObject private var imgLoader = ImageLoader()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
                .environmentObject(imgLoader)
        }
    }
}
