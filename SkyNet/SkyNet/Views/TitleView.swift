//
//  TitleView.swift
//  Sky
//
//  Created by Sanny on 2026/6/13.
//
import SwiftUI

struct TitleView: View {
    var body: some View {
        VStack(alignment: .center, spacing: 15) {
            Text("SKYNET")
                .font(.largeTitle)
                .kerning(10)
                
            
            Text("Scanning deep space")
                .foregroundStyle(.gray)
        }
        .fontDesign(.monospaced)
    }
}

#Preview {
    TitleView()
}
