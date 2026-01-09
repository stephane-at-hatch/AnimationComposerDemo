import ListCoordinator
import ModularNavigation
import SwiftUI

public extension AppCoordinator {
    @MainActor
    static func liveBuilder(
        dependencies: Dependencies
    ) -> DestinationBuilder<DestinationView> {
        DestinationBuilder { destination, mode, navigationClient in
            let viewState: DestinationViewState
            
            switch destination.type {
            case .external(let externalDestination):
                switch externalDestination {
                case .list:
                    let listCoordinatorDependencies = dependencies.buildChild(ListCoordinator.Dependencies.self)
                    let listCoordinatorBuilder = ListCoordinator.liveBuilder(dependencies: listCoordinatorDependencies)
                    viewState = .list(listCoordinatorBuilder)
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
