//
//  RingView.swift
//  ProgressIndicators
//
//  Created by Stephane Magne
//

import SwiftUI

struct RingView: View {
    let progress: Double // 0.0 to 1.0
    var lineWidth: CGFloat = 8
    var trackColor: Color = .secondary.opacity(0.2)
    var fillColor: Color = .blue

    var body: some View {
        ZStack {
            // Background track
            Circle()
                .stroke(trackColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))

            // Filled portion
            Circle()
                .trim(from: 0, to: progress)
                .stroke(fillColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90)) // Start from top
        }
    }
}
