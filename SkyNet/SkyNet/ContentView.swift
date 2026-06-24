//
//  ContentView.swift
//  SkyNet
//
//  Created by Sanny on 2026/6/17.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        ScanningView()
    }
}

#Preview {
    ContentView()
        .environmentObject(SkyViewModel(total: 20, localName: UIDevice.current.name))
}
