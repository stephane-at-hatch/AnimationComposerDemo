import Foundation
import SwiftUI
import ProgressIndicatorsViews

/// RootView - bridges ViewModel to View
/// Owns the ViewModel, dispatches Actions to ViewModel methods
public struct ProgressIndicatorsRootView: View {
    @State private var viewModel: ProgressIndicatorsViewModel
    
    public init(viewModel: ProgressIndicatorsViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }
    
    public var body: some View {
        ProgressIndicatorsView(
            state: viewModel.viewState
        )
    }
}

#Preview {
    ProgressIndicatorsRootView(
        viewModel: ProgressIndicatorsViewModel()
    )
}
