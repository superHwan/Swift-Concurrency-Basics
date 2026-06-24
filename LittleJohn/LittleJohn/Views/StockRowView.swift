//
//  StockRowView.swift
//  LittleJohn
//
//  Created by Sanny on 2026/4/30.
//

import SwiftUI

struct StockRowView: View {
    var stock: String
    @Binding var selected: Set<String> // 此处要可修改
    @State private var isSelected = false
    
    var body: some View {
        Button {
            if selected.remove(stock) != nil { // 取消勾选
                isSelected = false
            } else { // 勾选
                selected.insert(stock)
                isSelected = true
            }
        } label: {
            HStack(spacing: 20) {
                HStack {
                    if isSelected {
                        Image(systemName: "checkmark")
                    }
                }
                .frame(width: 20)
                
                Text(stock)
            }
            .font(.title)
            .foregroundStyle(.black)
        }
    }
}

#Preview("single") {
    StockRowView(stock: "BABA", selected: .constant(["BABA","FET"]))
}

#Preview("List") {
    ScrollView {
        StockRowView(stock: "BABA", selected: .constant(["BABA","FET"]))
        StockRowView(stock: "PET", selected: .constant(["BABA","FET"]))
        StockRowView(stock: "AB", selected: .constant(["BABA","AB"]))
        StockRowView(stock: "A", selected: .constant(["BABA","FET"]))
        StockRowView(stock: "BABAA", selected: .constant(["BABA","FET"]))
        
    }
}
