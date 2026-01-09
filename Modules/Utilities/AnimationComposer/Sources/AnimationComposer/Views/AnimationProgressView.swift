//
//  AnimationProgressView.swift
//  AnimationComposer
//
//  Created by Stephane Magne
//

import SwiftUI

public struct AnimationProgressView<Content: View>: View {

    @State private var composer: AnimationComposer
    private let content: (AnimationProgress) -> Content

    @State private var animatedProgress: Double
    @State private var animationGeneration: Int = 0

    public init(_ composer: AnimationComposer, @ViewBuilder content: @escaping (AnimationProgress) -> Content) {
        self._composer = State(initialValue: composer)
        self.content = content
        self._animatedProgress = State(initialValue: composer.linearProgress)
    }
    
    private func cancelAnimation() {
        // Increment generation to create a new modifier identity, killing the old animation
        animationGeneration += 1
        
        // Snap to current composer value
        animatedProgress = composer.linearProgress
    }

    public var body: some View {
        let progress = AnimationProgress(
            value: $animatedProgress,
            interactiveValue: Binding(
                get: { composer.linearProgress },
                set: { newValue in
                    cancelAnimation()
                    composer.linearProgress = newValue
                }
            ),
            cancel: cancelAnimation,
            composer: composer
        )

        content(progress)
            .background(
                // Isolate the modifier in a background view so .id() only affects it
                AnimationDriverView(
                    animatedProgress: animatedProgress,
                    composer: composer
                )
                .id(animationGeneration)
            )
            .onChange(of: animatedProgress) { _, newValue in
                // Sync to composer for non-animated changes (like reset button)
                // Guard avoids redundant sets during animation (modifier already syncs)
                if composer.linearProgress != newValue {
                    composer.linearProgress = newValue
                }
            }
    }
}

// MARK: - Animation Driver View

/// A hidden view that drives the animation. Isolated so we can use .id() to cancel animations
/// without affecting the main content.
private struct AnimationDriverView: View {
    
    var animatedProgress: Double
    var composer: AnimationComposer

    var body: some View {
        Color.clear
            .modifier(
                AnimationProgressSync(
                    animatedProgress: animatedProgress,
                    composer: composer
                )
            )
    }
}

// MARK: - Internal Sync Modifier

private struct AnimationProgressSync: AnimatableModifier {

    var animatedProgress: Double
    var composer: AnimationComposer

    var animatableData: Double {
        get { animatedProgress }
        set {
            animatedProgress = newValue
            composer.linearProgress = newValue
        }
    }

    func body(content: Content) -> some View {
        content
    }
}
