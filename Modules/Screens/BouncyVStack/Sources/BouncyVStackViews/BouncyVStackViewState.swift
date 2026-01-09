import UIComponents

/// Immutable snapshot of the UI's current display state
/// Contains only data the View needs to render - no business logic
@Copyable
public struct BouncyVStackViewState: Equatable {
    public let title: String
    public let demoItems: [DemoItem]

    public init(
        title: String = "BouncyVStack",
        demoItems: [DemoItem]
    ) {
        self.title = title
        self.demoItems = demoItems
    }
}

/// All possible user actions from this view
public enum BouncyVStackAction {
    case addItem(label: String)
}
