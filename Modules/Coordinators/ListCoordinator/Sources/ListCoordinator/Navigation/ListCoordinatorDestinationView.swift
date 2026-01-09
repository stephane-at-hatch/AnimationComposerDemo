import ModularNavigation
import SwiftUI

public extension ListCoordinator {
    struct DestinationView: View {
        let viewState: DestinationViewState
        let mode: NavigationMode
        let client: NavigationClient<Destination>
        
        init(
            viewState: DestinationViewState,
            mode: NavigationMode,
            client: NavigationClient<Destination>
        ) {
            self.viewState = viewState
            self.mode = mode
            self.client = client
        }
        
        public var body: some View {
            switch viewState {
            case .mainList(let viewModel):
                ListCoordinatorRootView(viewModel: viewModel)
            case .bouncyVStack(let builder):
                NavigationDestinationView(
                    previousClient: client,
                    destination: .public(.main),
                    mode: mode,
                    builderFunction: builder.buildDestination
                )
            case .progressIndicators(let builder):
                NavigationDestinationView(
                    previousClient: client,
                    destination: .public(.views),
                    mode: mode,
                    builderFunction: builder.buildDestination
                )
            case .animationExamples(let destination, let builder):
                NavigationDestinationView(
                    previousClient: client,
                    destination: destination,
                    mode: mode,
                    builderFunction: builder.buildDestination
                )
            }
        }
    }
}
