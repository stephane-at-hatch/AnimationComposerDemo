import ListCoordinator
import ModularNavigation
import SwiftUI

// MARK: - ViewState Enum

extension AppCoordinator {
    enum DestinationViewState {
        case list(ListCoordinator.DestinationBuilder<ListCoordinator.DestinationView>)
    }
}
