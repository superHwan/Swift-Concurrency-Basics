//
//  Button+Extensions.swift
//  SuperStorage
//
//  Created by Sanny on 2026/5/6.
//
import SwiftUI

extension Button {
    func grayBackgroundStyle() -> some View {
        self
            .frame(width: 150, height: 50, alignment: .leading)
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 5).fill(Color(.systemGray5)))
    }
}
