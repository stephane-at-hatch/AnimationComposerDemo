import SwiftUI

/// Coordinator view that switches between managed screens
public struct ListCoordinatorView: View {
    public let state: ListCoordinatorViewState
    public let onAction: (ListCoordinatorAction) -> Void

    public init(
        state: ListCoordinatorViewState,
        onAction: @escaping (ListCoordinatorAction) -> Void = { _ in },
    ) {
        self.state = state
        self.onAction = onAction
    }
    
    public var body: some View {
        List(state.animationTestRowItems) { rowItem in
            AnimationTestRowView(item: rowItem)
                .onTapGesture {
                    onAction(.navigatieToAnimationTest(rowItem.animationTest))
                }
        }
    }
}
