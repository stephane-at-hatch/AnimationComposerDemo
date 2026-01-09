import ModularNavigation
import SwiftUI

public extension AnimationExamples {
    @MainActor
    static func mockBuilder() -> DestinationBuilder<DestinationView> {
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

// MARK: - SwiftUI Preview

#Preview {
    let builder = AnimationExamples.mockBuilder()
    let rootClient = NavigationClient<RootDestination>.root()
    
    NavigationDestinationView(
        previousClient: rootClient,
        destination: .public(.onboarding),
        mode: .root,
        builderFunction: builder.buildDestination
    )
}
