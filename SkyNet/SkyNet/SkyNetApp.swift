//
//  SkyNetApp.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/17.
//

import SwiftUI

@main
struct SkyApp: App {
    @StateObject private var vm = SkyViewModel(total: 20, localName: UIDevice.current.name)
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
        }
    }
}
