import AnimationExamples
import BouncyVStack
import ModularNavigation
import ProgressIndicators
import SwiftUI

public extension ListCoordinator {
    @MainActor
    static func mockBuilder() -> DestinationBuilder<DestinationView> {
        DestinationBuilder { destination, mode, navigationClient in
            let viewState: DestinationViewState
            
            switch destination.type {
            case .public(let publicDestination):
                switch publicDestination {
                case .mainList:
                    let viewModel = ListCoordinatorViewModel(navigationClient: navigationClient)
                    viewState = .mainList(viewModel)
                }
            case .external(let externalDestination):
                switch externalDestination {
                case .bouncyVStack:
                    let builder = BouncyVStack.mockBuilder()
                    viewState = .bouncyVStack(builder)
                case .progressIndicators:
                    let builder = ProgressIndicators.mockBuilder()
                    viewState = .progressIndicators(builder)
                case .animationExamples(let animationExamplesDestination):
                    let builder = AnimationExamples.mockBuilder()
                    viewState = .animationExamples(destination: .public(animationExamplesDestination), builder: builder)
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
    let builder = ListCoordinator.mockBuilder()
    let rootClient = NavigationClient<RootDestination>.root()
    
    NavigationDestinationView(
        previousClient: rootClient,
        destination: .public(.mainList),
        mode: .root,
        builderFunction: builder.buildDestination
    )
}
