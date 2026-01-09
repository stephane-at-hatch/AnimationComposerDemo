import Foundation
import SwiftUI
import ListCoordinator
import ModularNavigation

/// ViewModel for AppCoordinator
/// Manages navigation state between screens
@MainActor
@Observable
public final class AppCoordinatorViewModel {
    // MARK: Dependencies

    let rootClient = NavigationClient<RootDestination>.root()
    let destinationBuilder: AppCoordinator.DestinationBuilder<AppCoordinator.DestinationView>

    // MARK: - Init

    public init(
        destinationBuilder: AppCoordinator.DestinationBuilder<AppCoordinator.DestinationView>
    ) {
        self.destinationBuilder = destinationBuilder
    }

    public func handleDeepLink(_ url: URL) {
        // TODO: Parse URL and navigate accordingly
    }
}
