//
//  AnimatedRingView.swift
//  ProgressIndicators
//
//  Created by Stephane Magne
//

import SwiftUI

struct AnimatedRingView: View {
    let progress: Double
    var lineWidth: CGFloat = 8
    var trackColor: Color = .secondary.opacity(0.2)
    var fillColor: Color = .blue
    var duration: TimeInterval = 0.4

    @State private var animatedProgress: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(trackColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))

            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(fillColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .onAppear {
            withAnimation(.snappy(duration: duration)) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { _, new in
            withAnimation(.snappy(duration: duration)) {
                animatedProgress = new
            }
        }
    }
}
