import ModularNavigation
import SwiftUI

public extension AnimationExamples {
    @MainActor
    static func liveBuilder(
        dependencies: Dependencies
    ) -> DestinationBuilder<DestinationView> {
        DestinationBuilder { destination, mode, navigationClient in
            let viewState: DestinationViewState
            
            switch destination.type {
            case .public(let publicDestination):
                switch publicDestination {
                case .problemStatement:
                    viewState = .problemStatement
                case .nutsBolts:
                    viewState = .nutsBolts
                case .overlapping:
                    viewState = .overlapping
                case .onboarding:
                    viewState = .onboarding
                case .scrollViewOnboarding:
                    viewState = .scrollViewOnboarding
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
