import Foundation
import SwiftUI
import BouncyVStackViews

/// RootView - bridges ViewModel to View
/// Owns the ViewModel, dispatches Actions to ViewModel methods
public struct BouncyVStackRootView: View {
    @State private var viewModel: BouncyVStackViewModel
    
    public init(viewModel: BouncyVStackViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }
    
    public var body: some View {
        BouncyVStackView(
            state: viewModel.viewState,
            onAction: { action in
                switch action {
                case .addItem(let label):
                    viewModel.addDemoItem(withLabel: label)
                }
            }
        )
    }
}

#Preview {
    BouncyVStackRootView(
        viewModel: BouncyVStackViewModel()
    )
}
