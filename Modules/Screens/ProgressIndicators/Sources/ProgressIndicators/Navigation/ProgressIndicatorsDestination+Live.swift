import ModularNavigation
import SwiftUI

public extension ProgressIndicators {
    @MainActor
    static func liveBuilder(
        dependencies: Dependencies
    ) -> DestinationBuilder<DestinationView> {
        DestinationBuilder { destination, mode, navigationClient in
            let viewState: DestinationViewState
            
            switch destination.type {
            case .public(let publicDestination):
                switch publicDestination {
                case .views:
                    viewState = .views(ProgressIndicatorsViewModel())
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
