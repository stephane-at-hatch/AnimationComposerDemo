import AnimationComposer
import SwiftUI

// MARK: - Simple Test View

public struct DemoNutsBoltsView: View {

    // 3 segments = 4 stops, 2 seconds total
    @State private var animationComposer = AnimationComposer.evenlySpaced(
        segmentCount: 3,
        totalDuration: 2
    )

    public init() {}

    public var body: some View {
        AnimationProgressView(animationComposer) { progress in
            VStack(spacing: 30) {

                // MARK: Global Progress
                VStack(spacing: 8) {
                    Text("Global Progress")
                        .font(.headline)

                    Text("\(animationComposer.linearProgress, specifier: "%.3f")")
                        .font(.system(.title2, design: .monospaced))

                    Text("Current Stop: \(animationComposer.currentStopIndex)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Slider(value: progress.interactiveValue, in: 0...1)
                        .padding(.horizontal, 40)
                }

                Divider()
                    .padding(.horizontal)

                // MARK: Individual Segment Sliders
                VStack(spacing: 8) {
                    Text("Individual Segments")
                        .font(.headline)

                    Text("Drag any slider to see \"up-the-chain\" progress")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    ForEach(Array(animationComposer.segments.enumerated()), id: \.offset) { index, segment in
                        SegmentSliderRow(segment: segment, index: index)
                    }
                }
                .padding(.horizontal)

                Divider()
                    .padding(.horizontal)

                // MARK: Visual Bars
                HStack(spacing: 20) {
                    ForEach(Array(animationComposer.segments.enumerated()), id: \.offset) { index, segment in
                        SegmentBox(segment: segment, index: index)
                    }
                }

                // MARK: Controls
                HStack(spacing: 16) {
                    Button("Previous") {
                        progress.animateToPreviousStop()
                    }
                    .buttonStyle(.bordered)

                    Button("Next") {
                        progress.animateToNextStop()
                    }
                    .buttonStyle(.bordered)
                }

                HStack(spacing: 16) {
                    Button("Play All") {
                        progress.animateToEnd()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Reset") {
                        progress.animateToStart(rate: 3.0)
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding()
        }
    }
}

// MARK: - Segment Slider Row

private struct SegmentSliderRow: View {

    @Bindable var segment: AnimationSegment
    let index: Int

    private let colors: [Color] = [.red, .orange, .green, .blue]

    var body: some View {
        HStack {
            Text("T\(index)")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(colors[index % colors.count])
                .frame(width: 30)

            Slider(value: $segment.linearProgress, in: 0...1)
                .tint(colors[index % colors.count])

            Text("\(segment.progress, specifier: "%.2f")")
                .font(.system(.caption, design: .monospaced))
                .frame(width: 40)
        }
    }
}

// MARK: - Segment Box

private struct SegmentBox: View {

    var segment: AnimationSegment
    let index: Int

    private let colors: [Color] = [.red, .orange, .green, .blue]

    var body: some View {
        VStack {
            Text("T\(index)")
                .font(.caption)
                .fontWeight(.semibold)

            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 60, height: 120)

                RoundedRectangle(cornerRadius: 8)
                    .fill(colors[index % colors.count])
                    .frame(width: 60, height: 120 * segment.progress)
            }

            Text("\(segment.progress, specifier: "%.2f")")
                .font(.caption2)
                .monospacedDigit()
        }
    }
}

// MARK: - Preview

#Preview {
    DemoNutsBoltsView()
}
