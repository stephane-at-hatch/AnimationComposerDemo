import AnimationComposer
import SwiftUI

// MARK: - Paper Fold View

/// A view that folds content like a piece of paper.
/// 
/// The fold sequence:
/// - Progress 0.00 - 0.25: Horizontal fold (top folds down onto bottom)
/// - Progress 0.25 - 0.50: First vertical fold (right folds onto left)
/// - Progress 0.50 - 0.75: Second vertical fold
/// - Progress 0.75 - 1.00: Third vertical fold
///
/// At progress = 0, content is fully visible.
/// At progress = 1, content is folded to 1/16th size in the bottom-left corner.
///
/// Usage:
/// ```swift
/// @State var suite = AnimationComposer(segmentCount: 4, totalDuration: 3.2)
///
/// AnimationProgressView(suite) { _ in
///     PaperFoldView(progress: suite.progress, backColor: .gray) {
///         MyContentView()
///     }
/// }
/// ```
public struct PaperFoldView<Content: View>: View {

    let segments: [AnimationSegment]
    let phase: Int
    let backColor: Color
    let cornerRadius: CGFloat
    let content: Content

    public init(
        segments: [AnimationSegment],
        phase: Int,
        backColor: Color,
        cornerRadius: CGFloat = 12,
        @ViewBuilder content: () -> Content
    ) {
        self.segments = segments
        self.phase = phase
        self.backColor = backColor
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    public var body: some View {
        GeometryReader { geometry in
            let size = geometry.size

            foldedContent(size: size)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
    }

    // MARK: - Fold Phases

    @ViewBuilder
    private func foldedContent(size: CGSize) -> some View {
        let segment: AnimationSegment = if phase >= 0 && phase < segments.count {
            segments[phase]
        } else {
            segments[3]
        }

        switch phase {
        case 0:
            // Horizontal fold
            HorizontalPaperFold(
                progress: segment.progress,
                backColor: backColor,
                cornerRadius: cornerRadius
            ) {
                content
            }
            .frame(width: size.width, height: size.height)

        case 1:
            // First vertical fold (full width → half width)
            // After horizontal fold: bottom corners are rounded
            VerticalPaperFold(
                progress: segment.progress,
                backColor: backColor,
                cornerRadius: cornerRadius,
                roundedCorners: .bottom
            )
            .frame(width: size.width, height: size.height / 2)

        case 2:
            // Second vertical fold (half width → quarter width)
            // After first vertical fold: only bottom-left is rounded
            VerticalPaperFold(
                progress: segment.progress,
                backColor: backColor,
                cornerRadius: cornerRadius,
                roundedCorners: .bottomLeft
            )
            .frame(width: size.width / 2, height: size.height / 2)

        default:
            // Third vertical fold (quarter width → eighth width)
            // After second vertical fold: all corners are square
            VerticalPaperFold(
                progress: segment.progress,
                backColor: backColor,
                cornerRadius: cornerRadius,
                roundedCorners: .none
            )
            .frame(width: size.width / 4, height: size.height / 2)
        }
    }
}

public struct ManualPaperFoldView<Content: View>: View {

    let progress: Double
    let backColor: Color
    let cornerRadius: CGFloat
    let content: Content
    
    public init(
        progress: Double,
        backColor: Color,
        cornerRadius: CGFloat = 12,
        @ViewBuilder content: () -> Content
    ) {
        self.progress = progress
        self.backColor = backColor
        self.cornerRadius = cornerRadius
        self.content = content()
    }
    
    public var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            
            foldedContent(size: size)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
    }
    
    // MARK: - Fold Phases
    
    @ViewBuilder
    private func foldedContent(size: CGSize) -> some View {
        // Map progress to 4 phases
        let phase = min(3, Int(progress * 4))
        let phaseProgress = (progress * 4).truncatingRemainder(dividingBy: 1)
        
        // Handle exact boundaries (progress = 0.25, 0.5, 0.75, 1.0)
        let adjustedPhase = progress >= 1.0 ? 3 : phase
        let adjustedProgress = progress >= 1.0 ? 1.0 : (phase == Int(progress * 4) ? phaseProgress : 0)
        
        switch adjustedPhase {
        case 0:
            // Horizontal fold
            HorizontalPaperFold(
                progress: adjustedProgress,
                backColor: backColor,
                cornerRadius: cornerRadius
            ) {
                content
            }
            .frame(width: size.width, height: size.height)
            
        case 1:
            // First vertical fold (full width → half width)
            // After horizontal fold: bottom corners are rounded
            VerticalPaperFold(
                progress: adjustedProgress,
                backColor: backColor,
                cornerRadius: cornerRadius,
                roundedCorners: .bottom
            )
            .frame(width: size.width, height: size.height / 2)
            
        case 2:
            // Second vertical fold (half width → quarter width)
            // After first vertical fold: only bottom-left is rounded
            VerticalPaperFold(
                progress: adjustedProgress,
                backColor: backColor,
                cornerRadius: cornerRadius,
                roundedCorners: .bottomLeft
            )
            .frame(width: size.width / 2, height: size.height / 2)
            
        default:
            // Third vertical fold (quarter width → eighth width)
            // After second vertical fold: all corners are square
            VerticalPaperFold(
                progress: adjustedProgress,
                backColor: backColor,
                cornerRadius: cornerRadius,
                roundedCorners: .none
            )
            .frame(width: size.width / 4, height: size.height / 2)
        }
    }
}

// MARK: - Horizontal Paper Fold

/// Folds content horizontally - top half folds down onto bottom half.
private struct HorizontalPaperFold<Content: View>: View {
    
    let progress: Double
    let backColor: Color
    let cornerRadius: CGFloat
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let halfHeight = size.height / 2
            
            ZStack(alignment: .top) {
                // Bottom half - stationary
                BottomHalf(
                    content: content,
                    fullSize: size,
                    foldProgress: progress,
                    cornerRadius: cornerRadius
                )
                .frame(width: size.width, height: halfHeight)
                .offset(y: halfHeight)
                
                // Top half - folds down
                TopHalf(
                    content: content,
                    fullSize: size,
                    progress: progress,
                    backColor: backColor,
                    cornerRadius: cornerRadius
                )
                .frame(width: size.width, height: halfHeight)
            }
        }
    }
}

// MARK: - Top Half

private struct TopHalf<Content: View>: View {
    
    @ViewBuilder let content: () -> Content
    let fullSize: CGSize
    let progress: Double
    let backColor: Color
    let cornerRadius: CGFloat
    
    private let perspective: CGFloat = 0.4
    
    var body: some View {
        let foldAngle = Angle(degrees: 180 * progress)
        let shadowIntensity = pow(sin(progress * .pi), 2)
        
        // Back side fully visible by 90° (progress 0.5)
        let backSideOpacity = min(1, progress * 2)
        
        content()
            .frame(width: fullSize.width, height: fullSize.height)
            .frame(width: fullSize.width, height: fullSize.height / 2, alignment: .top)
            .clipped()
            .overlay {
                UnevenRoundedRectangle(
                    topLeadingRadius: cornerRadius,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: cornerRadius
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
            .shadow(
                color: .black.opacity(0.25 * shadowIntensity),
                radius: 8 * shadowIntensity,
                y: 4 * shadowIntensity
            )
    }
}

// MARK: - Bottom Half

private struct BottomHalf<Content: View>: View {
    
    @ViewBuilder let content: () -> Content
    let fullSize: CGSize
    let foldProgress: Double
    let cornerRadius: CGFloat
    
    var body: some View {
        let shadowIntensity = pow(sin(foldProgress * .pi), 2) * 0.3
        
        content()
            .frame(width: fullSize.width, height: fullSize.height)
            .frame(width: fullSize.width, height: fullSize.height / 2, alignment: .bottom)
            .clipped()
            .overlay {
                UnevenRoundedRectangle(
                    topLeadingRadius: 0,
                    bottomLeadingRadius: cornerRadius,
                    bottomTrailingRadius: cornerRadius,
                    topTrailingRadius: 0
                )
                .fill(.black.opacity(shadowIntensity))
            }
    }
}

// MARK: - Rounded Corners Option

private enum RoundedCorners {
    case bottom      // bottom-left and bottom-right
    case bottomLeft  // only bottom-left
    case none        // all square corners
}

// MARK: - Vertical Paper Fold

/// A solid-colored rectangle that folds vertically (right onto left).
private struct VerticalPaperFold: View {
    
    let progress: Double
    let backColor: Color
    let cornerRadius: CGFloat
    let roundedCorners: RoundedCorners
    
    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let halfWidth = size.width / 2
            
            HStack(spacing: 0) {
                // Left half - stationary
                LeftHalf(
                    backColor: backColor,
                    foldProgress: progress,
                    cornerRadius: cornerRadius,
                    roundedCorners: roundedCorners
                )
                .frame(width: halfWidth, height: size.height)
                
                // Right half - folds left
                RightHalf(
                    backColor: backColor,
                    progress: progress,
                    cornerRadius: cornerRadius,
                    roundedCorners: roundedCorners
                )
                .frame(width: halfWidth, height: size.height)
            }
        }
    }
}

// MARK: - Right Half

private struct RightHalf: View {
    
    let backColor: Color
    let progress: Double
    let cornerRadius: CGFloat
    let roundedCorners: RoundedCorners
    
    private let perspective: CGFloat = 0.3
    
    var body: some View {
        let foldAngle = Angle(degrees: 180 * progress)
        let shadowIntensity = pow(sin(progress * .pi), 2)
        
        // Right half: bottom-right corner is rounded if roundedCorners == .bottom
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: 0,
            bottomLeadingRadius: 0,
            bottomTrailingRadius: roundedCorners == .bottom ? cornerRadius : 0,
            topTrailingRadius: 0
        )
        
        shape
            .fill(backColor)
            .shadow(
                color: .black.opacity(0.25 * shadowIntensity),
                radius: 8 * shadowIntensity,
                x: -4 * shadowIntensity
            )
            .rotation3DEffect(
                -foldAngle,
                axis: (x: 0, y: 1, z: 0),
                anchor: .leading,
                perspective: perspective
            )
    }
}

// MARK: - Left Half

private struct LeftHalf: View {
    
    let backColor: Color
    let foldProgress: Double
    let cornerRadius: CGFloat
    let roundedCorners: RoundedCorners
    
    var body: some View {
        let shadowIntensity = pow(sin(foldProgress * .pi), 2) * 0.3
        
        // Left half: bottom-left corner is rounded unless roundedCorners == .none
        let bottomLeftRadius: CGFloat = roundedCorners == .none ? 0 : cornerRadius
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: 0,
            bottomLeadingRadius: bottomLeftRadius,
            bottomTrailingRadius: 0,
            topTrailingRadius: 0
        )
        
        shape
            .fill(backColor)
            .overlay {
                shape
                    .fill(.black.opacity(shadowIntensity))
            }
    }
}

// MARK: - Preview

#Preview("Paper Fold View") {
    PaperFoldPreviewContainer()
}

private struct PaperFoldPreviewContainer: View {
    @State private var progress: Double = 0

    private let cornerRadius: CGFloat = 12

    var body: some View {
        ManualPaperFoldControlsContainer(
            progress: $progress,
            backColor: Color(red: 0.4, green: 0.3, blue: 0.9),
            cornerRadius: cornerRadius
        ) {
            RoundedRectangle(cornerRadius: cornerRadius)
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
                .frame(width: 280, height: 200)
        }
    }
}

public struct ManualPaperFoldControlsContainer<Content: View>: View {

    @State private var size: CGSize = .zero

    @Binding var progress: Double
    let backColor: Color
    let cornerRadius: CGFloat
    let content: Content

    public init(
        progress: Binding<Double>,
        backColor: Color,
        cornerRadius: CGFloat = 12,
        @ViewBuilder content: () -> Content
    ) {
        self._progress = progress
        self.backColor = backColor
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: 10) {
            ManualPaperFoldView(
                progress: progress,
                backColor: backColor,
                cornerRadius: cornerRadius
            ) {
                GeometryReader { geomerty in
                    content
                        .onGeometryChange(for: CGSize.self) { proxy in
                            proxy.size
                        } action: { newSize in
                            self.size = newSize
                        }
                }
            }
            .frame(width: size.width, height: size.height)


            VStack(spacing: 4) {
                Text("Progress: \(progress, specifier: "%.2f")")
                    .monospacedDigit()
                
                Slider(value: $progress, in: 0...1)
                    .padding(.horizontal, 40)
                
                HStack(spacing: 16) {
                    Button("Fold") {
                        withAnimation(.spring(duration: 2.0)) {
                            progress = 1
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("Unfold") {
                        withAnimation(.spring(duration: 2.0)) {
                            progress = 0
                        }
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
}

public struct PaperFoldControlsContainer<Content: View>: View {

    @State private var size: CGSize = .zero

    private var progress: AnimationProgress

    let segments: [AnimationSegment]
    let phase: Int

    let backColor: Color
    let cornerRadius: CGFloat
    let content: Content

    public init(
        progress: AnimationProgress,
        segments: [AnimationSegment],
        phase: Int,
        backColor: Color,
        cornerRadius: CGFloat = 12,
        @ViewBuilder content: () -> Content
    ) {
        self.progress = progress
        self.segments = segments
        self.phase = phase
        self.backColor = backColor
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: 10) {
            PaperFoldView(
                segments: segments,
                phase: phase,
                backColor: backColor,
                cornerRadius: cornerRadius
            ) {
                GeometryReader { geomerty in
                    content
                        .onGeometryChange(for: CGSize.self) { proxy in
                            proxy.size
                        } action: { newSize in
                            self.size = newSize
                        }
                }
            }
            .frame(width: size.width, height: size.height)


            VStack(spacing: 4) {
                Text("Progress: \(progress.value.wrappedValue, specifier: "%.2f")")
                    .monospacedDigit()

                Slider(value: progress.interactiveValue, in: 0...1)
                    .padding(.horizontal, 40)

                HStack(spacing: 16) {
                    Button("Fold") {
                        progress.animateToEnd()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Unfold") {
                        progress.animateToStart()
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
}
