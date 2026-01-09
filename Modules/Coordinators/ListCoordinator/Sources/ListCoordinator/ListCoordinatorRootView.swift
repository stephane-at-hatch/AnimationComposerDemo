import Foundation
import SwiftUI
import ListCoordinatorViews
// TODO: Import screen modules
// import FeatureA
// import FeatureB

/// RootView - bridges ViewModel to View and provides screen implementations
public struct ListCoordinatorRootView: View {
    @State private var viewModel: ListCoordinatorViewModel
    
    public init(
        viewModel: ListCoordinatorViewModel
    ) {
        self._viewModel = State(initialValue: viewModel)
    }
    
    public var body: some View {
        ListCoordinatorView(
            state: viewModel.viewState,
            onAction: { action in
                switch action {
                case .navigatieToAnimationTest(let animationTest):
                    viewModel.navigateToAnimationTest(animationTest)
                }
            }
        )
    }
}
