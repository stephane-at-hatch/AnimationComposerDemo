import AnimationExamples
import BouncyVStack
import ModularNavigation
import ProgressIndicators
import SwiftUI

// MARK: - ViewState Enum

extension ListCoordinator {
    enum DestinationViewState {
        // public
        case mainList(ListCoordinatorViewModel)
        // external
        case bouncyVStack(BouncyVStack.DestinationBuilder<BouncyVStack.DestinationView>)
        case progressIndicators(ProgressIndicators.DestinationBuilder<ProgressIndicators.DestinationView>)
        case animationExamples(
            destination: AnimationExamples.Destination,
            builder: AnimationExamples.DestinationBuilder<AnimationExamples.DestinationView>
        )
    }
}
