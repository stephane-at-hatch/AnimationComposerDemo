//
//  SuiteContentView.swift
//  AnimationExamples
//
//  Created by Stephane Magne
//

import AnimationComposer
import SwiftUI

struct SuiteContentView: View {

    @State private var animationComposer: AnimationComposer

    init(animationComposer: AnimationComposer) {
        self._animationComposer = State(initialValue: animationComposer)
    }

    var body: some View {
        AnimationProgressView(animationComposer) { progress in
            VStack {
                HStack {
                    StageView(
                        segment: animationComposer.segments[0],
                        front: ImageTower(imageName: "house.fill", color: .red),
                        back: ImageTower(imageName: "arcade.stick.console", color: .blue),
                        cancelAnimation: progress.cancel
                    )
                    StageView(
                        segment: animationComposer.segments[1],
                        front: ImageTower(imageName: "cat", color: .yellow),
                        back: ImageTower(imageName: "dog", color: .purple),
                        hasSubObserver: true,
                        cancelAnimation: progress.cancel
                    )
                    StageView(
                        segment: animationComposer.segments[2],
                        front: ImageTower(imageName: "clock", color: .green),
                        back: ImageTower(imageName: "car", color: .orange),
                        cancelAnimation: progress.cancel
                    )
                    StageView(
                        segment: animationComposer.segments[3],
                        front: ImageTower(imageName: "sun.max.fill", color: .indigo),
                        back: ImageTower(imageName: "cloud.fill", color: .mint),
                        cancelAnimation: progress.cancel
                    )
                }

                Spacer()
                    .frame(height: 40)

                Text("Progress: \(animationComposer.linearProgress, specifier: "%.3f")")
                    .font(.caption)
                    .monospacedDigit()

                // Uses interactiveValue - auto-cancels animation on drag
                Slider(value: progress.interactiveValue, in: 0...1)
                    .padding(.horizontal, 40)

                Spacer()
                    .frame(height: 20)

                Button("Next Stage") {
                    let currentProgress = progress.value.wrappedValue
                    let segmentCount = Double(animationComposer.segments.count)
                    let currentStage = floor(currentProgress * segmentCount)
                    let nextStageEnd = min((currentStage + 1) / segmentCount, 1.0)

                    withAnimation(.easeInOut(duration: 0.5)) {
                        progress.value.wrappedValue = nextStageEnd
                    }
                }

                Spacer()
                    .frame(height: 20)

                Button("Full Sequence") {
                    withAnimation(.linear(duration: 4)) {
                        progress.value.wrappedValue = 1
                    }
                }

                Spacer()
                    .frame(height: 20)

                Button("Bouncy Full") {
                    withAnimation(.bouncy(duration: 2, extraBounce: 0.2)) {
                        progress.value.wrappedValue = 1
                    }
                }

                Spacer()
                    .frame(height: 20)

                Button("Reset") {
                    progress.cancel()
                    progress.value.wrappedValue = 0
                }
            }
        }
    }
}

struct StageView<F: View, B: View>: View {

    @Bindable private var segment: AnimationSegment
    @Bindable private var subSegment: AnimationSegment

    let front: F
    let back: B
    let hasSubObserver: Bool
    let cancelAnimation: () -> Void

    init(segment: AnimationSegment,
         front: F,
         back: B,
         hasSubObserver: Bool = false,
         cancelAnimation: @escaping () -> Void) {
        self.segment = segment
        self.front = front
        self.back = back
        self.hasSubObserver = hasSubObserver
        self.cancelAnimation = cancelAnimation

        if hasSubObserver {
            subSegment = segment.observer(with: .easeInOut, from: 0.25, to: 0.75)
        } else {
            subSegment = segment
        }
    }

    var body: some View {
        VStack {
            FlipView(
                frontView: front,
                backView: back,
                axis: .horizontal,
                progress: segment.progress
            )

            Spacer()
                .frame(height: 10)

            // Stage slider - cancels animation on interaction
            Slider(value: stageBinding, in: 0...1)
                .frame(width: 80)

            Text("\(segment.progress, specifier: "%.2f")")
                .font(.caption2)
                .monospacedDigit()

            if hasSubObserver {
                Spacer()
                    .frame(height: 10)

                Text("Sub: \(subSegment.progress, specifier: "%.2f")")
                    .font(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    /// Binding that cancels animation before updating stage progress
    private var stageBinding: Binding<Double> {
        Binding(
            get: { segment.progress },
            set: { newValue in
                cancelAnimation()
                segment.linearProgress = newValue
            }
        )
    }
}

#Preview {
    let animationComposer = AnimationComposer.withRatios([1, 1, 1, 1], totalDuration: 2)
    SuiteContentView(animationComposer: animationComposer)
}
