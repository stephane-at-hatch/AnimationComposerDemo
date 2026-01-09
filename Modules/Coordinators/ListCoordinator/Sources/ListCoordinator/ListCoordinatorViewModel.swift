import Foundation
import ListCoordinatorViews
import ModularNavigation
import SwiftUI

/// ViewModel for ListCoordinator
/// Manages navigation state between screens
@MainActor
@Observable
public final class ListCoordinatorViewModel {

    // MARK: - Dependencies

    private var navigationClient: NavigationClient<ListCoordinator.Destination>

    // MARK: - State

    private var rowItems: [AnimationTestRowItem]

    // MARK: - Computed ViewState

    public var viewState: ListCoordinatorViewState {
        ListCoordinatorViewState(
            animationTestRowItems: rowItems
        )
    }
    
    // MARK: - Init
    
    public init(
        navigationClient: NavigationClient<ListCoordinator.Destination>
    ) {
        self.navigationClient = navigationClient
        self.rowItems = [
            AnimationTestRowItem(
                systemImage: "mail.stack",
                color: .yellow,
                title: "Bouncy VStack",
                description: "Similar to apps like Scotiabank... a way to animate in new items into the VStack",
                completionState: .completed,
                animationTest: .bouncyVStack
            ),
            AnimationTestRowItem(
                systemImage: "progress.indicator",
                color: .blue,
                title: "Progress Indicators",
                description: "A collection of different progress indicators",
                completionState: .wip,
                animationTest: .progressIndicators
            ),
            AnimationTestRowItem(
                systemImage: "newspaper.fill",
                color: .black,
                title: "Animation Problem",
                description: "Why do we need the AnimationComposer tool?",
                completionState: .completed,
                animationTest: .animationExamplesProblemStatement
            ),
            AnimationTestRowItem(
                systemImage: "wrench.and.screwdriver.fill",
                color: .purple,
                title: "AnimationComposer Demo",
                description: "A breakdown of how AnimationComposer works",
                completionState: .completed,
                animationTest: .animationExamplesDemo
            ),
            AnimationTestRowItem(
                systemImage: "link",
                color: .pink,
                title: "AnimationComposer Overlapping Demo",
                description: "Demonstration of flexibility",
                completionState: .completed,
                animationTest: .animationExamplesOverlappingDemo
            ),
            AnimationTestRowItem(
                systemImage: "lifepreserver.fill",
                color: .red,
                title: "Onboarding Demo",
                description: "A fully fleshed out demo simulating onboarding",
                completionState: .completed,
                animationTest: .animationExamplesOnboardingDemo
            ),
            AnimationTestRowItem(
                systemImage: "lifepreserver.fill",
                color: .green,
                title: "Onboarding Demo with ScrollView",
                description: "A fully fleshed out demo simulating onboarding, uses ScrollView to track progress",
                completionState: .completed,
                animationTest: .animationExamplesScrollViewOnboardingDemo
            ),
        ]
    }
    
    // MARK: - Navigation Methods
    
    public func navigateToAnimationTest(_ animationTest: AnimationTest) {
        let destination: ListCoordinator.Destination.External
        switch animationTest {
        case .bouncyVStack:
            destination = .bouncyVStack
        case .progressIndicators:
            destination = .progressIndicators
        case .animationExamplesProblemStatement:
            destination = .animationExamples(.problemStatement)
        case .animationExamplesDemo:
            destination = .animationExamples(.nutsBolts)
        case .animationExamplesOverlappingDemo:
            destination = .animationExamples(.overlapping)
        case .animationExamplesOnboardingDemo:
            destination = .animationExamples(.onboarding)
        case .animationExamplesScrollViewOnboardingDemo:
            destination = .animationExamples(.scrollViewOnboarding)
        }
        navigationClient.push(.external(destination))
    }
}
