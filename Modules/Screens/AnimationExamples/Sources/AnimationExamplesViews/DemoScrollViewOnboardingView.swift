//
//  DemoScrollViewOnboardingView.swift
//  AnimationExamples
//
//  Created by Stephane Magne
//

import AnimationComposer
import SwiftUI

public struct DemoScrollViewOnboardingView: View {
    public init() {}

    public var body: some View {
        if #available(iOS 18.0, *) {
            ParallaxOnboardingDemoView()
        } else {
            ScrollDrivenOnboardingiOS17DemoView()
        }
    }
}

// MARK: - Main View

@available(iOS 18.0, *)
public struct ParallaxOnboardingDemoView: View {

    static let screens: [OnboardingScreen] = [
        OnboardingScreen(
            id: 0,
            backgroundImage: .squareSpring,
            title: "Welcome",
            subtitle: "Begin your journey with us",
            systemIcon: "sparkles"
        ),
        OnboardingScreen(
            id: 1,
            backgroundImage: .squareSummer,
            title: "Discover",
            subtitle: "Explore new possibilities",
            systemIcon: "magnifyingglass"
        ),
        OnboardingScreen(
            id: 2,
            backgroundImage: .squareFall,
            title: "Create",
            subtitle: "Build something beautiful",
            systemIcon: "paintbrush.pointed"
        ),
        OnboardingScreen(
            id: 3,
            backgroundImage: .squareWinter,
            title: "Get Started",
            subtitle: "Your adventure awaits",
            systemIcon: "arrow.right.circle"
        ),
    ]

    private let screens = ParallaxOnboardingDemoView.screens

    @State private var animationComposer: AnimationComposer

    @State private var scrollPosition = ScrollPosition()

    public init() {
        // 4 screens → 3 segment between them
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
            GeometryReader { geometry in
                ZStack {
                    // MARK: Visual Content Layer (driven by progress, doesn't scroll)
                    visualContent(screenWidth: geometry.size.width, progress: progress)
                }
            }
        }
    }

    // MARK: - Visual Content (same as OnboardingDemoView)

    @ViewBuilder
    private func visualContent(screenWidth: Double, progress: AnimationProgress) -> some View {
        ZStack {
            // Background Layer with parallax
            backgroundStack(progress: progress)

            // MARK: Invisible Scroll Gesture Layer (iOS 18+) or Next Button (iOS 17)
            scrollGestureLayer(
                screenWidth: screenWidth,
                progress: progress
            )

            // Page Number Flip (tappable to advance)
            pageNumberFlip(progress: progress)

            // Foreground Content Layer
            foregroundContent

            // Progress indicator at bottom
            progressIndicator(progress: progress)
        }
    }

    // MARK: - Scroll Gesture Layer

    /// An invisible scrollable area that captures swipe gestures.
    /// The scroll offset is mapped to AnimationComposer progress.
    private func scrollGestureLayer(screenWidth: CGFloat, progress: AnimationProgress) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 0) {
                // Create N invisible "pages" for N screens
                // Total scrollable width = screenWidth * (screens.count - 1)
                // because at progress=0 we're at page 0, at progress=1 we're at page N-1
                ForEach(0..<screens.count, id: \.self) { index in
                    Color.clear
                        .frame(width: screenWidth)
                        .id(index)

                }
            }
            .scrollTargetLayout()
        }
        .scrollPosition($scrollPosition)
        .scrollTargetBehavior(.paging)
        .scrollIndicators(.hidden)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            // Get the content offset (how far we've scrolled)
            geometry.contentOffset.x
        } action: { oldOffset, newOffset in
            // Map scroll offset to progress (0...1)
            // Total scrollable distance = screenWidth * (screens.count - 1)
            let totalScrollableDistance = screenWidth * CGFloat(screens.count - 1)
            guard totalScrollableDistance > 0 else { return }

            let normalizedProgress = Double(newOffset / totalScrollableDistance)
            let clampedProgress = min(1.0, max(0.0, normalizedProgress))

            // Update via interactiveValue to cancel any running animations
            progress.interactiveValue.wrappedValue = clampedProgress
        }
    }

    // MARK: - Progress Indicator

    private func progressIndicator(progress: AnimationProgress) -> some View {
        VStack {
            Spacer()

            HStack(spacing: 12) {
                let currentStopIndex = animationComposer.currentStopIndex
                ForEach(screens.indices, id: \.self) { screenIndex in
                    let isActive = currentScreenIndex(for: progress.value.wrappedValue) == screenIndex
                    Circle()
                        .fill(isActive ? Color.white : Color.white.opacity(0.4))
                        .frame(width: 8, height: 8)
                        .scaleEffect(isActive ? 1.2 : 1.0)
                        .animation(.easeInOut(duration: 0.2), value: isActive)
                        .contentShape(Circle().scale(2.5)) // Larger tap target
                        .onTapGesture {
                            progress.animateToStop(at: screenIndex, rate: Double(abs(currentStopIndex - screenIndex)) * 3.0) {
                                scrollPosition.scrollTo(id: screenIndex)
                            }
                        }
                }
            }
            .padding()
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
            .padding(.bottom, 40)
        }
    }

    // MARK: - Background Stack

    /// Backgrounds are stacked bottom-to-top (last screen at bottom).
    /// Each background wipes away during its outgoing segment to reveal the next.
    /// Parallax effect shifts images slightly as the global progress changes.
    private func backgroundStack(progress: AnimationProgress) -> some View {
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

                ParallaxOnboardingBackground(
                    screen: screen,
                    wipeProgress: wipeProgress,
                    globalProgress: progress.value.wrappedValue,
                    screenIndex: screenIndex,
                    totalScreens: screens.count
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
    /// Tappable to advance to the next page.
    private func pageNumberFlip(progress: AnimationProgress) -> some View {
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
                .contentShape(Circle())
                .padding(.trailing, 20)
                .onTapGesture {
                    progress.animateToNextStop {
                        scrollPosition.scrollTo(id: animationComposer.currentStopIndex)
                    }
                }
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

    /// Returns which screen index is currently active based on progress
    private func currentScreenIndex(for progress: Double) -> Int {
        let stops = animationComposer.stops
        // Use a larger tolerance (1%) to handle floating point imprecision from scroll geometry
        for (index, stop) in stops.enumerated().reversed() {
            if progress >= stop - 0.01 {
                return min(index, screens.count - 1)
            }
        }
        return 0
    }
}

public struct ScrollDrivenOnboardingiOS17DemoView: View {
    public init() {}

    public var body: some View {
        Text("This would look pretty cool if you were on iOS 18")
    }
}

// MARK: - Preview

#Preview {
    if #available(iOS 18.0, *) {
        ParallaxOnboardingDemoView()
    } else {
        ScrollDrivenOnboardingiOS17DemoView()
    }
}
