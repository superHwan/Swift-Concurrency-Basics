//
//  SuperStorageApp.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/2.
//

import SwiftUI

@main
struct SuperStorageApp: App {
    @StateObject private var vm = SSViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
        }
    }
}
