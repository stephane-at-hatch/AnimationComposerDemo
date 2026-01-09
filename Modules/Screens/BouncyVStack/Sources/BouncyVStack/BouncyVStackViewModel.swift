import Foundation
import SwiftUI
import BouncyVStackViews

/// ViewModel for BouncyVStack
/// Uses computed ViewState pattern (DreamState default)
/// Private domain state, public computed viewState
@MainActor
@Observable
public final class BouncyVStackViewModel {
    // MARK: - State

    private var demoItems: [DemoItem]

    // MARK: - Computed ViewState (automatically updates when domain state changes)
    
    public var viewState: BouncyVStackViewState {
        BouncyVStackViewState(
            title: "BouncyVStack",
            demoItems: demoItems
        )
    }
    
    // MARK: - Init
    
    public init() {
        self.demoItems = [DemoItem(title: "First")]
    }
    
    // MARK: - Public Methods (called by RootView in response to Actions)
    
    public func addDemoItem(withLabel label: String) {
        demoItems.append(DemoItem(title: label))
    }
}
