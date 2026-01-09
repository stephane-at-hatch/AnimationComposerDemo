import ListCoordinator
import ModularNavigation
import SwiftUI

public extension AppCoordinator {
    @MainActor
    static func mockBuilder() -> DestinationBuilder<DestinationView> {
        DestinationBuilder { destination, mode, navigationClient in
            let viewState: DestinationViewState
            
            switch destination.type {
            case .external(let externalDestination):
                switch externalDestination {
                case .list:
                    let builder = ListCoordinator.mockBuilder()
                    viewState = .list(builder)
                }
            }
            
            return DestinationView(
                viewState: viewState,
                mode: mode,
                client: navigationClient
            )
        }
    }
}
