import SwiftUI

/// Lightweight view for BouncyVStack
/// Pure presentation - no business logic, no ViewModel knowledge
/// Accepts state + onAction closure (DreamState pattern)
public struct BouncyVStackView: View {
    public let state: BouncyVStackViewState
    public let onAction: (BouncyVStackAction) -> Void
    
    public init(
        state: BouncyVStackViewState,
        onAction: @escaping (BouncyVStackAction) -> Void = { _ in }
    ) {
        self.state = state
        self.onAction = onAction
    }
    
    public var body: some View {
        ScrollView {
            RevealingStack(state.demoItems) { item in
                DemoRow(title: item.title)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
            }

            Spacer()

            Button("Add Next") {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) {
                    onAction(.addItem(label: "Item \(state.demoItems.count + 1)"))
                }
            }
            .buttonStyle(.borderedProminent)
            .padding()
        }
        .navigationTitle(state.title)
    }
}
