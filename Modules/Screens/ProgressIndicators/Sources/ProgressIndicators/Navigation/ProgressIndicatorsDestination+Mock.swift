import ModularNavigation
import SwiftUI

public extension ProgressIndicators {
    @MainActor
    static func mockBuilder() -> DestinationBuilder<DestinationView> {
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

// MARK: - SwiftUI Preview

#Preview {
    let builder = ProgressIndicators.mockBuilder()
    let rootClient = NavigationClient<RootDestination>.root()
    
    NavigationDestinationView(
        previousClient: rootClient,
        destination: .public(.views),
        mode: .root,
        builderFunction: builder.buildDestination
    )
}
