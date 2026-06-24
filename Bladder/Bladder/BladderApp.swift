//
//  BladderApp.swift
//  Bladder
//
//  Created by Sanny on 2026/5/17.
//

import SwiftUI

@main
struct BladderApp: App {
    @StateObject private var vm = BladderViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
        }
    }
}
