import Foundation
import SwiftUI
import ListCoordinator
import ModularNavigation

/// RootView - bridges ViewModel to View and provides screen implementations
public struct AppCoordinatorRootView: View {

    let viewModel: AppCoordinatorViewModel

    public init(
        viewModel: AppCoordinatorViewModel
    ) {
        self.viewModel = viewModel
    }
    
    public var body: some View {
        NavigationDestinationView(
            previousClient: viewModel.rootClient,
            destination: .external(.list),
            mode: .root,
            builderFunction: viewModel.destinationBuilder.buildDestination
        )
    }
}
