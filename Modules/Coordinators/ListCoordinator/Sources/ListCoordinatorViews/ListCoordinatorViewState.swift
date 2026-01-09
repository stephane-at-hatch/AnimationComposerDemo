import UIComponents

public enum AnimationTest: Int, Equatable, CaseIterable {
    case bouncyVStack
    case progressIndicators
    case animationExamplesProblemStatement
    case animationExamplesDemo
    case animationExamplesOverlappingDemo
    case animationExamplesOnboardingDemo
    case animationExamplesScrollViewOnboardingDemo
}

/// Immutable snapshot of the coordinator's current display state
@Copyable
public struct ListCoordinatorViewState: Equatable {

    public let animationTestRowItems: [AnimationTestRowItem]

    public init(
        animationTestRowItems: [AnimationTestRowItem]
    ) {
        self.animationTestRowItems = animationTestRowItems
    }
}

/// All possible navigation actions
public enum ListCoordinatorAction {
    case navigatieToAnimationTest(AnimationTest)
}
