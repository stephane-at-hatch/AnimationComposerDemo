import AnimationComposer
import SwiftUI

// MARK: - Combined Paper Fold View

/// A view that demonstrates a complete paper folding sequence:
/// Stop 0: Fully unfolded
/// Stop 1: Folded horizontally (half height)
/// Stop 2: Folded vertically (quarter size)
public struct CombinedPaperFoldView: View {
    
    // 4 segments = 5 stops
    @State private var animationComposer = AnimationComposer.evenlySpaced(segmentCount: 4, totalDuration: 3.2)

    public init() {}
    
    public var body: some View {
        AnimationProgressView(animationComposer) { progress in
            VStack(spacing: 40) {
                // The folding paper
                paperView
                    .frame(width: 280, height: 200)
                
                controls(progress: progress)
            }
        }
    }
    
    @ViewBuilder
    private var paperView: some View {
        let segments = animationComposer.segments

        if segments[0].progress < 1 {
            // Phase 1: Horizontal fold (full size → half height)
            HorizontalFoldEffect(progress: segments[0].progress) {
                PaperContent()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        } else if segments[1].progress < 1 {
            // Phase 2: First vertical fold (280 × 100 → 140 × 100)
            VerticalFoldEffect(progress: segments[1].progress) {
                Phase1Content()
            }
            .frame(width: 280, height: 100)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        } else if segments[2].progress < 1 {
            // Phase 3: Second vertical fold (140 × 100 → 70 × 100)
            VerticalFoldEffect(progress: segments[2].progress) {
                Phase2Content()
            }
            .frame(width: 140, height: 100)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        } else {
            // Phase 4: Third vertical fold (70 × 100 → 35 × 100)
            VerticalFoldEffect(progress: segments[3].progress) {
                Phase3Content()
            }
            .frame(width: 70, height: 100)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
    }
    
    private func controls(progress: AnimationProgress) -> some View {
        VStack(spacing: 16) {
            // Progress display
            HStack(spacing: 12) {
                VStack {
                    Text("Global")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text("\(animationComposer.linearProgress, specifier: "%.2f")")
                        .font(.caption)
                        .monospacedDigit()
                }
                
                ForEach(Array(animationComposer.segments.enumerated()), id: \.offset) { index, segment in
                    VStack {
                        Text("T\(index)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text("\(segment.progress, specifier: "%.2f")")
                            .font(.caption)
                            .monospacedDigit()
                    }
                }
                
                VStack {
                    Text("Stop")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text("\(animationComposer.currentStopIndex)")
                        .font(.caption)
                        .monospacedDigit()
                }
            }
            
            Slider(value: progress.interactiveValue, in: 0...1)
                .padding(.horizontal, 40)
            
            // Navigation buttons
            HStack(spacing: 16) {
                Button("Unfold") {
                    progress.animateToPreviousStop()
                }
                .buttonStyle(.bordered)
                
                Button("Fold") {
                    progress.animateToNextStop()
                }
                .buttonStyle(.bordered)
            }
            
            HStack(spacing: 16) {
                Button("Fold All") {
                    progress.animateToEnd()
                }
                .buttonStyle(.borderedProminent)
                
                Button("Unfold All") {
                    progress.animateToStart()
                }
                .buttonStyle(.bordered)
            }
        }
    }
}

// MARK: - Folded Paper Content

/// Content for T1 (first vertical fold)
/// This is what we see after the horizontal fold - solid color, no text
private struct Phase1Content: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(red: 0.4, green: 0.3, blue: 0.9))
    }
}

/// Content for T2 (second vertical fold)
private struct Phase2Content: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(Color(red: 0.4, green: 0.3, blue: 0.9))
    }
}

/// Content for T3 (third vertical fold)  
private struct Phase3Content: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color(red: 0.4, green: 0.3, blue: 0.9))
    }
}

/// Content for T4 (fourth vertical fold)
private struct Phase4Content: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color(red: 0.4, green: 0.3, blue: 0.9))
    }
}

// MARK: - Paper Fold View

/// A view that demonstrates a paper folding effect.
/// Phase 1: Horizontal fold (top folds down onto bottom)
public struct HorizontalFoldTestView: View {

    @State private var foldProgress: Double = 0
    @State private var isAnimating = false
    
    public init() {}
    
    public var body: some View {
        VStack(spacing: 40) {
            HorizontalFoldEffect(progress: foldProgress) {
                PaperContent()
            }
            .frame(width: 280, height: 200)
            
            controls
        }
    }
    
    private var controls: some View {
        VStack(spacing: 16) {
            Text("Fold Progress: \(foldProgress, specifier: "%.2f")")
                .monospacedDigit()
            
            Slider(value: $foldProgress, in: 0...1)
                .padding(.horizontal, 40)
            
            Button(isAnimating ? "Reset" : "Animate Fold") {
                if isAnimating {
                    withAnimation(.spring(duration: 0.6)) {
                        foldProgress = 0
                    }
                } else {
                    withAnimation(.spring(duration: 0.8, bounce: 0.2)) {
                        foldProgress = 1
                    }
                }
                isAnimating.toggle()
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

// MARK: - Paper Content

/// The actual content being folded - isolated in its own view
private struct PaperContent: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(
                LinearGradient(
                    colors: [.blue, .purple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                VStack(spacing: 0) {
                    Text("TOP")
                        .font(.title2.bold())
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    Text("BOTTOM")
                        .font(.title2.bold())
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
    }
}

// MARK: - Horizontal Fold Effect

/// Folds content horizontally - top half folds down onto stationary bottom half.
private struct HorizontalFoldEffect<Content: View>: View {
    
    let progress: Double
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let halfHeight = size.height / 2
            
            ZStack(alignment: .top) {
                // Bottom half - stationary, always visible underneath
                BottomHalf(content: content, fullSize: size, foldProgress: progress)
                    .frame(width: size.width, height: halfHeight)
                    .offset(y: halfHeight)
                
                // Top half - folds down over the bottom
                TopHalf(content: content, fullSize: size, progress: progress)
                    .frame(width: size.width, height: halfHeight)
            }
        }
    }
}

// MARK: - Top Half

/// Shows the top half of content and applies the fold rotation.
private struct TopHalf<Content: View>: View {
    
    @ViewBuilder let content: () -> Content
    let fullSize: CGSize
    let progress: Double
    
    private let perspective: CGFloat = 0.4
    
    // Color for the back of the paper
    private let backColor = Color(red: 0.4, green: 0.3, blue: 0.9)
    
    var body: some View {
        let foldAngle = Angle(degrees: 180 * progress)
        
        // Shadow eases in, peaks around mid-fold, eases out
        // Using squared sin for gentler ramp-up
        let shadowIntensity = pow(sin(progress * .pi), 2)
        
        // Back side visibility: starts at 0, fully visible by 90° (progress 0.5)
        let backSideOpacity = min(1, progress * 2)
        
        content()
            .frame(width: fullSize.width, height: fullSize.height)
            .frame(width: fullSize.width, height: fullSize.height / 2, alignment: .top)
            .clipped()
            // Overlay the back side color, fully opaque by 90°
            .overlay {
                UnevenRoundedRectangle(
                    topLeadingRadius: 12,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: 12
                )
                .fill(backColor)
                .opacity(backSideOpacity)
            }
            .rotation3DEffect(
                -foldAngle,
                axis: (x: 1, y: 0, z: 0),
                anchor: .bottom,
                perspective: perspective
            )
            // Shadow cast by the lifted paper
            .shadow(
                color: .black.opacity(0.25 * shadowIntensity),
                radius: 8 * shadowIntensity,
                y: 4 * shadowIntensity
            )
    }
}

// MARK: - Bottom Half

/// Shows the bottom half of content. Stationary.
private struct BottomHalf<Content: View>: View {
    
    @ViewBuilder let content: () -> Content
    let fullSize: CGSize
    let foldProgress: Double
    
    var body: some View {
        // Shadow overlay intensity - darkens bottom half as top folds over it
        // Squared sin for gentler ease-in
        let shadowIntensity = pow(sin(foldProgress * .pi), 2) * 0.3
        
        content()
            .frame(width: fullSize.width, height: fullSize.height)
            .frame(width: fullSize.width, height: fullSize.height / 2, alignment: .bottom)
            .clipped()
            // Darken the bottom half as the top half casts shadow on it
            .overlay {
                Rectangle()
                    .fill(.black.opacity(shadowIntensity))
            }
    }
}

// MARK: - Vertical Fold Effect

/// Folds content vertically - right half folds left onto stationary left half.
private struct VerticalFoldEffect<Content: View>: View {
    
    let progress: Double
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let halfWidth = size.width / 2
            
            HStack(spacing: 0) {
                // Left half - stationary
                LeftHalf(content: content, fullSize: size, foldProgress: progress)
                    .frame(width: halfWidth, height: size.height)
                
                // Right half - folds left over the left half
                RightHalf(content: content, fullSize: size, progress: progress)
                    .frame(width: halfWidth, height: size.height)
            }
        }
    }
}

// MARK: - Right Half

/// Shows the right half of content and applies the fold rotation.
private struct RightHalf<Content: View>: View {
    
    @ViewBuilder let content: () -> Content
    let fullSize: CGSize
    let progress: Double
    
    private let perspective: CGFloat = 0.3
    
    var body: some View {
        let foldAngle = Angle(degrees: 180 * progress)
        
        // Shadow eases in, peaks around mid-fold, eases out
        let shadowIntensity = pow(sin(progress * .pi), 2)
        
        content()
            .frame(width: fullSize.width, height: fullSize.height)
            .frame(width: fullSize.width / 2, height: fullSize.height, alignment: .trailing)
            .clipped()
            // Rotate around the left edge (the fold seam)
            .rotation3DEffect(
                -foldAngle,
                axis: (x: 0, y: 1, z: 0),
                anchor: .leading,
                perspective: perspective
            )
            .shadow(
                color: .black.opacity(0.25 * shadowIntensity),
                radius: 8 * shadowIntensity,
                x: -4 * shadowIntensity
            )
    }
}

// MARK: - Left Half

/// Shows the left half of content. Stationary.
private struct LeftHalf<Content: View>: View {
    
    @ViewBuilder let content: () -> Content
    let fullSize: CGSize
    let foldProgress: Double
    
    var body: some View {
        // Shadow overlay intensity
        let shadowIntensity = pow(sin(foldProgress * .pi), 2) * 0.3
        
        content()
            .frame(width: fullSize.width, height: fullSize.height)
            .frame(width: fullSize.width / 2, height: fullSize.height, alignment: .leading)
            .clipped()
            .overlay {
                Rectangle()
                    .fill(.black.opacity(shadowIntensity))
            }
    }
}

// MARK: - Preview

#Preview("Paper Fold - Combined") {
    CombinedPaperFoldView()
}

#Preview("Paper Fold - Horizontal") {
    HorizontalFoldTestView()
}

#Preview("Paper Fold - Vertical") {
    VerticalFoldTestView()
}

/// Test view for vertical fold in isolation
private struct VerticalFoldTestView: View {
    @State private var foldProgress: Double = 0
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 40) {
            VerticalFoldEffect(progress: foldProgress) {
                PaperContent()
            }
            .frame(width: 280, height: 100) // Half height to simulate already-folded state
            
            VStack(spacing: 16) {
                Text("Fold Progress: \(foldProgress, specifier: "%.2f")")
                    .monospacedDigit()
                
                Slider(value: $foldProgress, in: 0...1)
                    .padding(.horizontal, 40)
                
                Button(isAnimating ? "Reset" : "Animate Fold") {
                    if isAnimating {
                        withAnimation(.spring(duration: 0.6)) {
                            foldProgress = 0
                        }
                    } else {
                        withAnimation(.spring(duration: 0.8, bounce: 0.2)) {
                            foldProgress = 1
                        }
                    }
                    isAnimating.toggle()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}
