import AnimationExamples
import ModularNavigation
import SwiftUI

// MARK: - Destination Enum

public extension ListCoordinator {
    struct Destination: Hashable {
        public enum Public: Hashable {
            case mainList
        }

        public enum External: Hashable {
            case bouncyVStack
            case progressIndicators
            case animationExamples(AnimationExamples.Destination.Public)
        }

        enum DestinationType: Hashable {
            case `public`(Public)
            case external(External)
        }

        var type: DestinationType

        init(_ destination: Public) {
            self.type = .public(destination)
        }

        init(_ destination: External) {
            self.type = .external(destination)
        }

        public static func `public`(_ destination: Public) -> Destination {
            self.init(destination)
        }

        static func external(_ destination: External) -> Destination {
            self.init(destination)
        }
    }
}

// MARK: - Destination Builder

public extension ListCoordinator {
    @MainActor
    struct DestinationBuilder<DestinationView: View> {
        public let buildDestination: ModularNavigation.DestinationBuilder<Destination, DestinationView>
        
        public init(
            buildDestination: @escaping ModularNavigation.DestinationBuilder<Destination, DestinationView>
        ) {
            self.buildDestination = buildDestination
        }
    }
}
