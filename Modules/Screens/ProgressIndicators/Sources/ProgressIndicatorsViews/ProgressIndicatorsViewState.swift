import UIComponents

public enum ProgressState: Equatable {
    case empty
    case percent(Double)
    case indefinite
}

/// Immutable snapshot of the UI's current display state
/// Contains only data the View needs to render - no business logic
@Copyable
public struct ProgressIndicatorsViewState: Equatable {
    let progressState1: ProgressState
    let progressState2: ProgressState

    public init(
        progressState1: ProgressState,
        progressState2: ProgressState
    ) {
        self.progressState1 = progressState1
        self.progressState2 = progressState2
    }
}

extension ProgressState {
    var percentage: Double {
        switch self {
        case .empty,
             .indefinite:
            return 0
        case .percent(let value):
            return value
        }
    }
}
