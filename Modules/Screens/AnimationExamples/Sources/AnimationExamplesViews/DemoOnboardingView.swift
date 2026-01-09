//
//  DemoOnboardingView.swift
//  AnimationExamples
//
//  Created by Stephane Magne
//

import AnimationComposer
import SwiftUI

// MARK: - Model

struct OnboardingScreen {
    let id: Int
    let backgroundImage: ImageResource
    let title: String
    let subtitle: String
    let systemIcon: String
}

extension OnboardingScreen {

    static let screens: [OnboardingScreen] = [
        OnboardingScreen(
            id: 0,
            backgroundImage: .seasonSpring,
            title: "Welcome",
            subtitle: "Begin your journey with us",
            systemIcon: "sparkles"
        ),
        OnboardingScreen(
            id: 1,
            backgroundImage: .seasonSummer,
            title: "Discover",
            subtitle: "Explore new possibilities",
            systemIcon: "magnifyingglass"
        ),
        OnboardingScreen(
            id: 2,
            backgroundImage: .seasonFall,
            title: "Create",
            subtitle: "Build something beautiful",
            systemIcon: "paintbrush.pointed"
        ),
        OnboardingScreen(
            id: 3,
            backgroundImage: .seasonWinter,
            title: "Get Started",
            subtitle: "Your adventure awaits",
            systemIcon: "arrow.right.circle"
        ),
    ]
}

// MARK: - Main View

public struct DemoOnboardingView: View {

    private let screens = OnboardingScreen.screens

    @State private var animationComposer: AnimationComposer

    public init() {
        // 4 screens → 3 segments between them
        // With 0.25s overlap for smooth content cross-fades
        self._animationComposer = State(
            initialValue: AnimationComposer.evenlySpaced(
                segmentCount: OnboardingScreen.screens.count - 1,
                overlapDuration: 0.25,
                totalDuration: 5.0
            )
        )
    }

    public var body: some View {
        AnimationProgressView(animationComposer) { progress in
            ZStack {
                // MARK: Background Layer
                backgroundStack

                // MARK: Page Number Flip
                pageNumberFlip

                // MARK: Foreground Content Layer
                foregroundContent

                // MARK: Controls (for testing)
                controlsOverlay(progress: progress)
            }
        }
    }

    // MARK: - Background Stack

    /// Backgrounds are stacked bottom-to-top (last screen at bottom).
    /// Each background wipes away during its outgoing segment to reveal the next.
    private var backgroundStack: some View {
        ZStack {
            // Stack in reverse: screen 3 at bottom, screen 0 on top
            ForEach(screens.indices.reversed(), id: \.self) { screenIndex in
                let screen = screens[screenIndex]

                // Last screen (index 3) is the base layer - no wipe needed
                // Other screens wipe away during their outgoing segment
                let wipeProgress: Double = {
                    if screenIndex == screens.count - 1 {
                        return 0 // Base layer, always fully visible
                    } else {
                        // Screen N wipes away during segment[N]
                        return animationComposer.segments[screenIndex].mainSubstage?.progress ?? 0
                    }
                }()

                OnboardingBackground(
                    screen: screen,
                    wipeProgress: wipeProgress
                )
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Foreground Content

    /// Content visibility based on stops/segments model:
    /// - Screen 0: starts visible, exits during segment[0]
    /// - Screen N (middle): enters during segment[N-1], exits during segment[N]
    /// - Screen last: enters during segment[last], stays visible
    private var foregroundContent: some View {
        ZStack {
            ForEach(screens.indices, id: \.self) { screenIndex in
                let screen = screens[screenIndex]

                // Determine which segments affect this screen
                let enterSegment: AnimationSegment? = screenIndex > 0
                    ? animationComposer.segments[screenIndex - 1]
                    : nil
                let exitSegment: AnimationSegment? = screenIndex < screens.count - 1
                    ? animationComposer.segments[screenIndex]
                    : nil

                OnboardingContent(
                    screen: screen,
                    enterProgress: enterSegment?.progress,
                    exitProgress: exitSegment?.progress
                )
            }
        }
    }

    // MARK: - Page Number Flip

    /// A flipping page number indicator in the top-right corner.
    /// Shows the current page number and flips to the next during segments.
    private var pageNumberFlip: some View {
        VStack {
            HStack {
                Spacer()

                ZStack {
                    // We stack all flip views, showing only the relevant one at each point
                    ForEach(animationComposer.segments.indices, id: \.self) { segmentIndex in
                        let segment = animationComposer.segments[segmentIndex]
                        let fromPage = segmentIndex + 1
                        let toPage = segmentIndex + 2

                        // Show this flip when:
                        // - Previous segments are complete (progress >= 1)
                        // - This segment is in progress or about to start
                        // - Next segments haven't started
                        let shouldShow: Bool = {
                            // Check if all previous segments are complete
                            let previousComplete = segmentIndex == 0 ||
                                animationComposer.segments[segmentIndex - 1].progress >= 1.0

                            // Check if this segment hasn't completed yet, or just completed
                            let thisNotFullyPast = segment.progress < 1.0 ||
                                (segmentIndex == animationComposer.segments.count - 1)

                            return previousComplete && thisNotFullyPast
                        }()

                        if shouldShow {
                            FlipView(
                                frontView: PageNumberView(number: fromPage, color: pageColor(for: segmentIndex)),
                                backView: PageNumberView(number: toPage, color: pageColor(for: segmentIndex + 1)),
                                axis: .horizontal,
                                perspective: 0.6,
                                progress: segment.progress
                            )
                        }
                    }

                    // Show page 1 before any segment starts
                    if animationComposer.segments.first?.progress ?? 0 == 0 {
                        PageNumberView(number: 1, color: pageColor(for: 0))
                    }
                }
                .frame(width: 60, height: 60)
                .padding(.trailing, 20)
            }

            Spacer()
        }
    }

    /// Returns a color for each page number
    private func pageColor(for index: Int) -> Color {
        let colors: [Color] = [
            .green,      // Spring - page 1
            .orange,     // Summer - page 2
            .red,        // Fall - page 3
            .blue        // Winter - page 4
        ]
        return colors[index % colors.count]
    }

    // MARK: - Controls Overlay

    private func controlsOverlay(progress: AnimationProgress) -> some View {
        VStack {
            Spacer()

            VStack(spacing: 16) {
                // Progress indicator - one dot per stop (screen)
                HStack {
                    ForEach(screens.indices, id: \.self) { screenIndex in
                        let isActive = currentScreenIndex(for: progress.value.wrappedValue) == screenIndex
                        Circle()
                            .fill(isActive ? Color.white : Color.white.opacity(0.4))
                            .frame(width: 8, height: 8)
                    }
                }

                // Buttons
                HStack(spacing: 20) {
                    Button("Reset") {
                        progress.animateToStart(rate: 6.0)
                    }
                    .buttonStyle(OnboardingButtonStyle())

                    Button("Play All") {
                        progress.animateToEnd()
                    }
                    .buttonStyle(OnboardingButtonStyle())

                    Button("Next") {
                        progress.animateToNextStop()
                    }
                    .buttonStyle(OnboardingButtonStyle())
                }

                // Slider
                Slider(value: progress.interactiveValue, in: 0...1)
                    .tint(.white)
                    .padding(.horizontal)

            }
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
            .padding()
        }
    }

    /// Returns which screen index is currently active based on progress
    private func currentScreenIndex(for progress: Double) -> Int {
        let stops = animationComposer.stops
        for (index, stop) in stops.enumerated().reversed() {
            if progress >= stop - 0.001 {
                return min(index, screens.count - 1)
            }
        }
        return 0
    }
}

// MARK: - Background Component

struct OnboardingBackground: View {
    let screen: OnboardingScreen
    let wipeProgress: Double

    var body: some View {
        DiagonalWipeImageView(
            image: Image(screen.backgroundImage),
            backgroundColor: nil,
            wipePercentage: wipeProgress
        )
    }
}

// MARK: - Content Component

struct OnboardingContent: View {
    let screen: OnboardingScreen

    /// Progress of the segment bringing this content IN (nil for first screen)
    let enterProgress: Double?

    /// Progress of the segment taking this content OUT (nil for last screen)
    let exitProgress: Double?

    // MARK: - Timing Configuration

    /// Exit completes by this point in the segment (0.0-1.0)
    /// Lower = exits faster, creating more "breath" before next content enters
    private let exitCompletesAt: Double = 0.4

    /// Enter starts at this point in the segment (0.0-1.0)
    /// Higher = enters later, creating more "breath" after previous content exits
    private let enterStartsAt: Double = 0.5

    // MARK: - Computed Animation Values

    /// Remapped exit progress: 0→exitCompletesAt maps to 0→1
    private var adjustedExitProgress: Double? {
        guard let exit = exitProgress else { return nil }
        return min(1.0, exit / exitCompletesAt)
    }

    /// Remapped enter progress: enterStartsAt→1 maps to 0→1
    private var adjustedEnterProgress: Double? {
        guard let enter = enterProgress else { return nil }
        guard enter > enterStartsAt else { return 0 }
        return (enter - enterStartsAt) / (1.0 - enterStartsAt)
    }

    /// Combined opacity based on enter/exit segments
    private var opacity: Double {
        // Handle exit - fades out quickly
        if let exit = adjustedExitProgress, exit > 0 {
            return 1.0 - exit
        }

        // Handle enter - fades in after delay
        if let enter = adjustedEnterProgress {
            return enter
        }

        // First screen starts fully visible
        if enterProgress == nil {
            return 1.0
        }

        return 0.0
    }

    /// Vertical offset based on enter/exit segments
    private var offsetY: Double {
        // Handle exit - slides up and out quickly
        if let exit = adjustedExitProgress, exit > 0 {
            return -50 * exit
        }

        // Handle enter - slides up from below after delay
        if let enter = adjustedEnterProgress, enter < 1.0 {
            return 50 * (1.0 - enter)
        }

        // First screen starts in place
        if enterProgress == nil {
            return 0
        }

        // Waiting to enter (before enterStartsAt)
        if let enter = enterProgress, enter <= enterStartsAt {
            return 50
        }

        return 0
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Icon
            Image(systemName: screen.systemIcon)
                .font(.system(size: 60, weight: .medium))
                .foregroundStyle(.white)
                .shadow(color: .black, radius: 1, x: 0, y: 1)
                .shadow(color: .black.opacity(0.5), radius: 8, x: 0, y: 4)

            // Title
            Text(screen.title)
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: .black, radius: 1, x: 0, y: 1)
                .shadow(color: .black.opacity(0.5), radius: 8, x: 0, y: 4)

            // Subtitle
            Text(screen.subtitle)
                .font(.title3)
                .fontWeight(.medium)
                .foregroundStyle(.white.opacity(0.95))
                .shadow(color: .black, radius: 1, x: 0, y: 1)
                .shadow(color: .black.opacity(0.5), radius: 6, x: 0, y: 3)

            Spacer()
            Spacer()
        }
        .opacity(opacity)
        .offset(y: offsetY)
    }
}

// MARK: - Button Style

struct OnboardingButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.black)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.white, in: RoundedRectangle(cornerRadius: 12))
            .opacity(configuration.isPressed ? 0.7 : 1.0)
    }
}

// MARK: - Page Number View

struct PageNumberView: View {
    let number: Int
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .fill(color.gradient)
                .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)

            Text("\(number)")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.3), radius: 1, x: 0, y: 1)
        }
    }
}

// MARK: - Preview

#Preview {
    DemoOnboardingView()
}
