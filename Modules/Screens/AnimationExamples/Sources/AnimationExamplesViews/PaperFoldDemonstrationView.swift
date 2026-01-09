//
//  DemoPaperFoldView.swift
//  AnimationExamples
//
//  Created by Stephane Magne
//

import AnimationComposer
import SwiftUI

public struct DemoPaperFoldView: View {

    let cornerRadius = 24.0

    // TOP
    @State private var progress: Double = 0

    // BOTTOM
    @State private var animationComposer = AnimationComposer.evenlySpaced(segmentCount: 4, totalDuration: 3.2)

    public init() { }

    public var body: some View {
        VStack(spacing: 40) {
            ManualPaperFoldControlsContainer(
                progress: $progress,
                backColor: .gray,
                cornerRadius: cornerRadius
            ) {
                RecipeCard(cornerRadius: cornerRadius)
                    .frame(width: 380, height: 260)
            }

            AnimationProgressView(animationComposer) { animationProgress in
                PaperFoldControlsContainer(
                    progress: animationProgress,
                    segments: animationComposer.segments,
                    phase: animationComposer.currentStopIndex,
                    backColor: .gray,
                    cornerRadius: cornerRadius
                ) {
                    RecipeCard(cornerRadius: cornerRadius)
                        .frame(width: 380, height: 260)
                }
            }
        }
    }
}

#Preview {
    DemoPaperFoldView()
}
