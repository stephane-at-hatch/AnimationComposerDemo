import AnimationExamples
import BouncyVStack
import ModularNavigation
import ProgressIndicators
import SwiftUI

public extension ListCoordinator {
    @MainActor
    static func liveBuilder(
        dependencies: Dependencies
    ) -> DestinationBuilder<DestinationView> {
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
                    let bouncyVStackDependencies = dependencies.buildChild(BouncyVStack.Dependencies.self)
                    let builder = BouncyVStack.liveBuilder(dependencies: bouncyVStackDependencies)
                    viewState = .bouncyVStack(builder)
                case .progressIndicators:
                    let bouncyVStackDependencies = dependencies.buildChild(ProgressIndicators.Dependencies.self)
                    let builder = ProgressIndicators.liveBuilder(dependencies: bouncyVStackDependencies)
                    viewState = .progressIndicators(builder)
                case .animationExamples(let animationExamplesDestination):
                    let animationExamplesDependencies = dependencies.buildChild(AnimationExamples.Dependencies.self)
                    let builder = AnimationExamples.liveBuilder(dependencies: animationExamplesDependencies)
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
