import SwiftUI

/// Lightweight view for ProgressIndicators
/// Pure presentation - no business logic, no ViewModel knowledge
/// Accepts state + onAction closure (DreamState pattern)
public struct ProgressIndicatorsView: View {
    public let state: ProgressIndicatorsViewState

    public init(
        state: ProgressIndicatorsViewState,
    ) {
        self.state = state
    }
    
    public var body: some View {
        VStack(spacing: 20) {
            RingView(
                progress: state.progressState1.percentage,
                lineWidth: 3,
                trackColor: .clear,
                fillColor: .red
            )
            .frame(width: 50, height: 50)

            AnimatedRingView(
                progress: state.progressState2.percentage,
                lineWidth: 3,
                trackColor: .clear,
                fillColor: .red
            )
            .frame(width: 50, height: 50)

            LoadingSpinner(
                lineWidth: 20,
                trackColor: .clear,
                colors: [.red, .purple, .yellow],
                cycleDuration: 3.0,
                gapSize: 0.08
            )
            .frame(width: 150, height: 150)
        }
        .padding()
    }
}

// MARK: - Previews

#Preview("Default") {
    ProgressIndicatorsView(
        state: ProgressIndicatorsViewState(
            progressState1: .percent(0.35),
            progressState2: .percent(0.75)
        )
    )
}
