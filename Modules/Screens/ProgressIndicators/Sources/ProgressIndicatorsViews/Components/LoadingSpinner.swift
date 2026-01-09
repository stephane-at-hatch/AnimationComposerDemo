//
//  LoadingSpinner.swift
//  ProgressIndicators
//
//  Created by Stephane Magne
//

import SwiftUI

struct LoadingSpinner: View {
    var lineWidth: CGFloat = 6
    var trackColor: Color = .secondary.opacity(0.15)
    var colors: [Color] = [.blue, .purple, .blue]
    var cycleDuration: Double = 1.4
    var gapSize: Double = 0.03  // 0.0 to ~0.5 (fraction of circle that's always empty)

    @State private var isRotating = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(trackColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))

            CorrectionLayer(cycleDuration: cycleDuration, gapSize: gapSize) {
                ChasingArc(lineWidth: lineWidth, colors: colors, cycleDuration: cycleDuration, gapSize: gapSize)
            }
        }
        .rotationEffect(.degrees(isRotating ? 360 : 0))
        .animation(
            .linear(duration: cycleDuration)
            .repeatForever(autoreverses: false),
            value: isRotating
        )
        .onAppear {
            isRotating = true
        }
    }
}

struct CorrectionLayer<Content: View>: View {
    var cycleDuration: Double
    var gapSize: Double
    @ViewBuilder let content: () -> Content

    @State private var correctionAngle: Double = 0

    // The arc resets by (1 - gapSize * 2) of a full rotation
    private var jumpDegrees: Double {
        (1.0 - gapSize * 2) * 360
    }

    var body: some View {
        content()
            .rotationEffect(.degrees(correctionAngle))
            .onAppear {
                applyCorrectionLoop()
            }
    }

    private func applyCorrectionLoop() {
        DispatchQueue.main.asyncAfter(deadline: .now() + cycleDuration) {
            correctionAngle += jumpDegrees
            applyCorrectionLoop()
        }
    }
}

struct ChasingArc: View {
    var lineWidth: CGFloat
    var colors: [Color]
    var cycleDuration: Double
    var gapSize: Double

    @State private var startProgress: Double = 0
    @State private var endProgress: Double

    private var maxEnd: Double { 1.0 - gapSize }
    private var catchUpPoint: Double { 1.0 - gapSize * 2 }

    init(lineWidth: CGFloat, colors: [Color], cycleDuration: Double, gapSize: Double) {
        self.lineWidth = lineWidth
        self.colors = colors
        self.cycleDuration = cycleDuration
        self.gapSize = gapSize
        self._endProgress = State(initialValue: gapSize)
    }

    private var gradientStroke: some ShapeStyle {
        AngularGradient(
            stops: [
                .init(color: colors.last ?? .blue, location: 0.0),
                .init(color: colors.first ?? .blue, location: 0.3),
                .init(color: colors.last ?? .purple, location: 1.0)
            ],
            center: .center,
            startAngle: .degrees(0),
            endAngle: .degrees(360)
        )
    }

    var body: some View {
        Circle()
            .trim(from: startProgress, to: endProgress)
            .stroke(gradientStroke, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            .rotationEffect(.degrees(-90))
            .onAppear {
                animateChase()
            }
    }

    private func animateChase() {
        let halfDuration = cycleDuration / 2

        // Grow: end pulls ahead
        withAnimation(.easeInOut(duration: halfDuration)) {
            endProgress = maxEnd
        }

        // Shrink: start catches up
        DispatchQueue.main.asyncAfter(deadline: .now() + halfDuration) {
            withAnimation(.easeInOut(duration: halfDuration)) {
                startProgress = catchUpPoint
            }
        }

        // Reset and loop
        DispatchQueue.main.asyncAfter(deadline: .now() + cycleDuration) {
            startProgress = 0
            endProgress = gapSize
            animateChase()
        }
    }
}
