//
//  ParallaxOnboardingBackground.swift
//  AnimationExamples
//
//  Created by Stephane Magne
//

import SwiftUI

// MARK: - Parallax Background Component

@available(iOS 18.0, *)
struct ParallaxOnboardingBackground: View {
    let screen: OnboardingScreen
    let wipeProgress: Double
    let globalProgress: Double
    let screenIndex: Int
    let totalScreens: Int

    /// Maximum horizontal shift in points (adjust to taste)
    private let maxParallaxShift: CGFloat = 80

    /// Calculates the parallax offset for this screen based on global progress.
    ///
    /// Each screen has a "home" position when it's the active screen.
    /// As progress moves away from that position, the image shifts.
    private var parallaxOffset: CGFloat {
        // Each screen "owns" a segment of the progress (0...1)
        // Screen 0 owns 0.0, Screen 1 owns 0.33, Screen 2 owns 0.66, Screen 3 owns 1.0
        let screenProgress = totalScreens > 1
            ? Double(screenIndex) / Double(totalScreens - 1)
            : 0

        // How far is the global progress from this screen's "home" position?
        // Negative = we're before this screen, Positive = we're past this screen
        let delta = globalProgress - screenProgress

        // Convert to offset: as we scroll right (increasing progress),
        // images should shift left (negative offset) to create parallax
        return -CGFloat(delta) * maxParallaxShift
    }

    /// Base offset to prevent empty space at parallax extremes
    private let baseOffset: CGFloat = -20

    var body: some View {
        DiagonalWipeImageView(
            image: Image(screen.backgroundImage),
            backgroundColor: nil,
            wipePercentage: wipeProgress,
            imageOffset: parallaxOffset + baseOffset
        )
    }
}
