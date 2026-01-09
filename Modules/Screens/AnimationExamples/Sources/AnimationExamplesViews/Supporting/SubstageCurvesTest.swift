//
//  SubstageCurvesTest.swift
//  AnimationExamples
//
//  Created by Stephane Magne
//

import AnimationComposer
import SwiftUI

struct SubstageCurvesTest: View {

    @State private var animationComposer = AnimationComposer.evenlySpaced(segmentCount: 1, totalDuration: 2.0)

    var body: some View {
        AnimationProgressView(animationComposer) { progress in
            VStack(spacing: 20) {
                
                Text("Substage Curves Test")
                    .font(.headline)
                
                Text("Single stage with multiple substages, each with different curves")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                SubstageTestView(segment: animationComposer.segments[0])

                Spacer().frame(height: 20)

                Text("Progress: \(animationComposer.linearProgress, specifier: "%.3f")")
                    .font(.caption)
                    .monospacedDigit()

                Slider(value: progress.interactiveValue, in: 0...1)
                    .padding(.horizontal, 40)

                HStack(spacing: 20) {
                    Button("Animate") {
                        progress.value.wrappedValue = 0
                        withAnimation(.linear(duration: 3)) {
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

struct SubstageTestView: View {
    
    @Bindable var segment: AnimationSegment

    // Create substages with different curves
    @State private var linearSubstage: AnimationSegment?
    @State private var easeInSubstage: AnimationSegment?
    @State private var easeOutSubstage: AnimationSegment?
    @State private var bouncySubstage: AnimationSegment?

    var body: some View {
        VStack(spacing: 16) {
            
            // Parent stage progress
            HStack {
                Text("Parent (linear)")
                    .font(.caption)
                    .frame(width: 100, alignment: .leading)
                
                ProgressBar(progress: segment.progress, color: .gray)

                Text("\(segment.progress, specifier: "%.2f")")
                    .font(.caption2)
                    .monospacedDigit()
                    .frame(width: 40)
            }
            
            Divider()
            
            Text("Substages (0.0 → 1.0 of parent)")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            // Linear substage
            if let substage = linearSubstage {
                SubstageRow(label: "Linear", substage: substage, color: .blue)
            }
            
            // Ease-in substage
            if let substage = easeInSubstage {
                SubstageRow(label: "Ease In", substage: substage, color: .green)
            }
            
            // Ease-out substage
            if let substage = easeOutSubstage {
                SubstageRow(label: "Ease Out", substage: substage, color: .orange)
            }
            
            // Custom bouncy curve (using cubic bezier)
            if let substage = bouncySubstage {
                SubstageRow(label: "Bouncy", substage: substage, color: .purple)
            }
            
            Divider()
            
            Text("Partial Substages (0.25 → 0.75 of parent)")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            // Show a substage that only runs during middle 50%
            PartialSubstageDemo(segment: segment)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
        .padding(.horizontal)
        .onAppear {
            // Create substages with different curves
            linearSubstage = segment.observer(with: .linear, from: 0, to: 1)
            easeInSubstage = segment.observer(with: .easeIn, from: 0, to: 1)
            easeOutSubstage = segment.observer(with: .easeOut, from: 0, to: 1)
            bouncySubstage = segment.observer(with: .cubicBezier(0.68, -0.55, 0.27, 1.55), from: 0, to: 1)
        }
    }
}

struct SubstageRow: View {
    let label: String
    @Bindable var substage: AnimationSegment
    let color: Color
    
    var body: some View {
        HStack {
            Text(label)
                .font(.caption)
                .frame(width: 100, alignment: .leading)
            
            ProgressBar(progress: substage.progress, color: color)

            Text("\(substage.progress, specifier: "%.2f")")
                .font(.caption2)
                .monospacedDigit()
                .frame(width: 40)
        }
    }
}

struct PartialSubstageDemo: View {
    
    @Bindable var segment: AnimationSegment
    @State private var partialLinear: AnimationSegment?
    @State private var partialEaseInOut: AnimationSegment?

    var body: some View {
        VStack(spacing: 8) {
            if let substage = partialLinear {
                HStack {
                    Text("Linear (25-75%)")
                        .font(.caption)
                        .frame(width: 100, alignment: .leading)
                    
                    // Show the partial range visually
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            // Full track (grayed out outside range)
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                            
                            // Active range background
                            Rectangle()
                                .fill(Color.cyan.opacity(0.3))
                                .frame(width: geo.size.width * 0.5)
                                .offset(x: geo.size.width * 0.25)
                            
                            // Progress within active range
                            Rectangle()
                                .fill(Color.cyan)
                                .frame(width: geo.size.width * 0.5 * substage.progress)
                                .offset(x: geo.size.width * 0.25)
                        }
                    }
                    .frame(height: 20)
                    .cornerRadius(4)
                    
                    Text("\(substage.progress, specifier: "%.2f")")
                        .font(.caption2)
                        .monospacedDigit()
                        .frame(width: 40)
                }
            }
            
            if let substage = partialEaseInOut {
                HStack {
                    Text("EaseInOut (25-75%)")
                        .font(.caption)
                        .frame(width: 100, alignment: .leading)
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                            
                            Rectangle()
                                .fill(Color.pink.opacity(0.3))
                                .frame(width: geo.size.width * 0.5)
                                .offset(x: geo.size.width * 0.25)
                            
                            Rectangle()
                                .fill(Color.pink)
                                .frame(width: geo.size.width * 0.5 * substage.progress)
                                .offset(x: geo.size.width * 0.25)
                        }
                    }
                    .frame(height: 20)
                    .cornerRadius(4)
                    
                    Text("\(substage.progress, specifier: "%.2f")")
                        .font(.caption2)
                        .monospacedDigit()
                        .frame(width: 40)
                }
            }
        }
        .onAppear {
            partialLinear = segment.observer(with: .linear, from: 0.25, to: 0.75)
            partialEaseInOut = segment.observer(with: .easeInOut, from: 0.25, to: 0.75)
        }
    }
}

struct ProgressBar: View {
    let progress: Double
    let color: Color
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                
                Rectangle()
                    .fill(color)
                    .frame(width: geo.size.width * progress)
            }
        }
        .frame(height: 16)
        .cornerRadius(4)
    }
}

#Preview {
    SubstageCurvesTest()
}
