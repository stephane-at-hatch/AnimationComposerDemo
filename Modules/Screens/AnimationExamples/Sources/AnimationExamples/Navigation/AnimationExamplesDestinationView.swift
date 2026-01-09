import AnimationExamplesViews
import ModularNavigation
import SwiftUI

public extension AnimationExamples {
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
            case .problemStatement:
                DemoPaperFoldView()
            case .nutsBolts:
                DemoNutsBoltsView()
            case .overlapping:
                OverlappingStagesTest()
            case .onboarding:
                DemoOnboardingView()
            case .scrollViewOnboarding:
                DemoScrollViewOnboardingView()
            }
        }
    }
}
