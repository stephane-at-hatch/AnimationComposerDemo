//
//  IntroOutroTest.swift
//  AnimationExamples
//
//  Created by Stephane Magne
//

import AnimationComposer
import SwiftUI

struct IntroOutroTest: View {

    // 4 stages over 4 seconds with 0.3s overlap between adjacent stages
    @State private var animationComposer = AnimationComposer.evenlySpaced(
        segmentCount: 3,
        overlapDuration: 0.3,
        curve: .easeInOut,
        totalDuration: 4.0
    )

    var body: some View {
        AnimationProgressView(animationComposer) { progress in
            ScrollView {
                VStack(spacing: 10) {

                    Text("Intro/Outro Overlap Test")
                        .font(.headline)
                    
                    Text("4 stages with 0.3s overlap")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text("Progress: \(animationComposer.linearProgress, specifier: "%.3f")")
                        .font(.caption)
                        .monospacedDigit()

                    // Show each stage with its intro/main/outro
                    ForEach(Array(animationComposer.segments.enumerated()), id: \.offset) { index, segment in
                        IntroOutroStageView(segment: segment, index: index)
                    }

                    Slider(value: progress.interactiveValue, in: 0...1)
                        .padding(.horizontal, 40)

                    HStack(spacing: 20) {
                        Button("Animate") {
                            progress.value.wrappedValue = 0
                            withAnimation(.linear(duration: 4)) {
                                progress.value.wrappedValue = 1
                            }
                        }
                        .buttonStyle(.borderedProminent)

                        Button("Reset") {
                            progress.value.wrappedValue = 0
                        }
                    }
                }
                .padding()
            }
        }
    }
}

struct IntroOutroStageView: View {
    
    @Bindable var segment: AnimationSegment
    let index: Int
    
    private let colors: [Color] = [.red, .orange, .green, .blue]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Stage \(index)")
                .font(.subheadline.bold())
            
            // Full stage progress
            HStack {
                Text("Full")
                    .font(.caption)
                    .frame(width: 50, alignment: .leading)
                
                ProgressBar(progress: segment.progress, color: colors[index % colors.count])

                Text("\(segment.progress, specifier: "%.2f")")
                    .font(.caption2)
                    .monospacedDigit()
                    .frame(width: 40)
            }
            
            // Intro subsegment
            if let intro = segment.enterSubstage {
                HStack {
                    Text("Intro")
                        .font(.caption)
                        .frame(width: 50, alignment: .leading)
                    
                    ProgressBar(progress: intro.progress, color: colors[index % colors.count].opacity(0.5))

                    Text("\(intro.progress, specifier: "%.2f")")
                        .font(.caption2)
                        .monospacedDigit()
                        .frame(width: 40)
                }
            }
            
            // Main substage
            if let main = segment.mainSubstage {
                HStack {
                    Text("Main")
                        .font(.caption)
                        .frame(width: 50, alignment: .leading)
                    
                    ProgressBar(progress: main.progress, color: colors[index % colors.count])

                    Text("\(main.progress, specifier: "%.2f")")
                        .font(.caption2)
                        .monospacedDigit()
                        .frame(width: 40)
                }
            }
            
            // Outro substage
            if let outro = segment.exitSubstage {
                HStack {
                    Text("Outro")
                        .font(.caption)
                        .frame(width: 50, alignment: .leading)
                    
                    ProgressBar(progress: outro.progress, color: colors[index % colors.count].opacity(0.5))

                    Text("\(outro.progress, specifier: "%.2f")")
                        .font(.caption2)
                        .monospacedDigit()
                        .frame(width: 40)
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

#Preview {
    IntroOutroTest()
}
