//
//  ContentView.swift
//  Sky
//
//  Created by Sanny on 2026/6/9.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ScanningView()
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(SkyViewModel(total: 20, localName: UIDevice.current.name))
}
