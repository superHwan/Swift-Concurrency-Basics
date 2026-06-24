//
//  ContentView.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/2.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        FileListView()
    }
}

#Preview {
    ContentView()
        .environmentObject(SSViewModel())
}
