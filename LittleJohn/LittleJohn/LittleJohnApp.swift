//
//  LittleJohnApp.swift
//  LittleJohn
//
//  Created by Sanny on 2026/4/25.
//

import SwiftUI

@main
struct LittleJohnApp: App {
    @StateObject private var vm = LJViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
        }
    }
}
