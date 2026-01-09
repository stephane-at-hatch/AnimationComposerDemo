//
//  OverlappingStagesTest.swift
//  AnimationExamples
//
//  Created by Stephane Magne
//

import AnimationComposer
import SwiftUI

public struct OverlappingStagesTest: View {

    @State private var animationComposer = AnimationComposer.withRanges(
        [
            AnimationComposer.Range(start: 0.0, end: 0.4, curve: .easeInOut),
            AnimationComposer.Range(start: 0.35, end: 0.8, curve: .cubicBezier(0.68, -0.6, 0.32, 2.2)),
            AnimationComposer.Range(start: 0.2, end: 0.64, curve: .easeInOut),
            AnimationComposer.Range(start: 0.6, end: 1.0, curve: .easeInOut)
        ],
        totalDuration: 4.0
    )

    public init() { }

    public var body: some View {
        AnimationProgressView(animationComposer) { progress in
            VStack(spacing: 30) {
                
                Text("Overlapping Stages Demo")
                    .font(.headline)
                
                Text("Progress: \(animationComposer.linearProgress, specifier: "%.3f")")
                    .font(.caption)
                    .monospacedDigit()

                // Visual timeline showing overlapping ranges
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(animationComposer.segments.enumerated()), id: \.offset) { index, segment in
                        OverlappingStageRow(
                            segment: segment,
                            index: index,
                            globalProgress: animationComposer.linearProgress
                        )
                    }
                }
                .padding(.horizontal)
                
                // Progress bars for each stage
                HStack(spacing: 20) {
                    ForEach(Array(animationComposer.segments.enumerated()), id: \.offset) { index, segment in
                        SegmentProgressBar(segment: segment, index: index)
                    }
                }
                .frame(height: 160)

                Slider(value: progress.interactiveValue, in: 0...1)
                    .padding(.horizontal, 40)

                VStack(spacing: 16) {
                    Button("Animate Next") {
                        progress.animateToNextStop()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Animate All") {
                        progress.animateToEnd()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Reset") {
                        progress.animateToStart(rate: 6.0)
                    }
                }
            }
            .padding()
        }
    }
}

struct OverlappingStageRow: View {
    
    @Bindable var segment: AnimationSegment
    let index: Int
    let globalProgress: Double
    
    private let colors: [Color] = [.red, .orange, .green, .blue]
    
    var body: some View {
        HStack {
            Text("Stage \(index)")
                .font(.caption)
                .frame(width: 50, alignment: .leading)
            
            GeometryReader { geo in
                let progress = max(segment.progress, 0)

                ZStack(alignment: .leading) {
                    // Background track
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                    
                    // Stage range indicator
                    Rectangle()
                        .fill(colors[index % colors.count].opacity(0.3))
                        .frame(width: geo.size.width * (segment.endOffset - segment.startOffset))
                        .offset(x: geo.size.width * segment.startOffset)

                    // Fill based on curved progress
                    Rectangle()
                        .fill(colors[index % colors.count])
                        .frame(width: geo.size.width * (segment.endOffset - segment.startOffset) * progress)
                        .offset(x: geo.size.width * segment.startOffset)

                    // Current position indicator
                    Rectangle()
                        .fill(Color.black)
                        .frame(width: 2)
                        .offset(x: geo.size.width * globalProgress - 1)
                }
            }
            .frame(height: 20)
            .clipShape(RoundedRectangle(cornerRadius: 4))
            
            Text("\(segment.progress, specifier: "%.2f")")
                .font(.caption2)
                .monospacedDigit()
                .frame(width: 35, alignment: .trailing)
        }
    }
}

struct SegmentProgressBar: View {

    @Bindable var segment: AnimationSegment
    let index: Int
    
    private let colors: [Color] = [.red, .orange, .green, .blue]
    
    var body: some View {
        VStack {
            Text("S\(index)")
                .font(.caption2)

            let progress = max(segment.progress, 0)

            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 40, height: 100)
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(colors[index % colors.count])
                    .frame(width: 40, height: 100 * progress)
            }
            
            Text("\(progress * 100, specifier: "%.0f")%")
                .font(.caption2)
                .monospacedDigit()
        }
    }
}

#Preview {
    OverlappingStagesTest()
}
