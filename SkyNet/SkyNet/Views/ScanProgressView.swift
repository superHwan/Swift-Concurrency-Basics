//
//  ScanProgressView.swift
//  Sky
//
//  Created by Sanny on 2026/6/13.
//
import SwiftUI

struct ScanProgressView: View {
    @Binding var scheduled: Int
    @Binding var countPerSecond: Double
    @Binding var completed: Int
    var total: Int
    
    @State private var isScanning = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 40) {
            ProgressView("\(scheduled) scheduled", value: Double(min(scheduled, total)), total: Double(total))
                .tint(colorForProgress(scheduled))
            
            ProgressView("\(countPerSecond, specifier: "%.2f") per sec", value: Double(min(countPerSecond, 10)), total: 10)
                .tint(colorForProgress(Int(countPerSecond))) // 截断
            
            
            ProgressView("\(completed) tasks completed", value: Double(min(completed, total)), total: Double(total))
        }
        .padding(10)
    }
    
    private func colorForProgress(_ num: Int) -> Color {
        switch num {
        case 0..<5: return .green
        case 5..<10: return .yellow
        case 10...: return .red
        default:
            return .red
        }
    }
}

#Preview {
    ScanProgressView(scheduled: .constant(14), countPerSecond: .constant(2.99), completed: .constant(18), total: 20)
}
