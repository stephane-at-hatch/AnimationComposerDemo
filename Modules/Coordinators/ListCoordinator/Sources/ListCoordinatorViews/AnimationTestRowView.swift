//
//  AnimationTestRowView.swift
//  ListCoordinator
//
//  Created by Stephane Magne
//

import SwiftUI

struct AnimationTestRowView: View {
    let item: AnimationTestRowItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.systemImage)
                .font(.title2)
                .foregroundStyle(item.color)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.body)
                    .fontWeight(.medium)

                Text(item.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            CompletionBadge(state: item.completionState)
        }
        .padding(.vertical, 8)
    }
}

struct CompletionBadge: View {
    let state: AnimationTestCompletionState

    var body: some View {
        Text(label)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }

    private var label: String {
        switch state {
        case .idea: "Idea"
        case .wip: "WIP"
        case .completed: "Done"
        }
    }

    private var color: Color {
        switch state {
        case .idea: .orange
        case .wip: .blue
        case .completed: .green
        }
    }
}

#Preview {
    let item = AnimationTestRowItem(
        systemImage: "square.and.arrow.up",
        color: .red,
        title: "Add new feature",
        description: "Create a new feature idea",
        completionState: .completed,
        animationTest: .bouncyVStack
    )

    AnimationTestRowView(item: item)
}

#Preview {
    let item = AnimationTestRowItem(
        systemImage: "cat.fill",
        color: .blue,
        title: "Bouncy VStack",
        description: "New stages are animated in cleanly",
        completionState: .wip,
        animationTest: .bouncyVStack
    )

    AnimationTestRowView(item: item)
}

#Preview {
    let item = AnimationTestRowItem(
        systemImage: "star.fill",
        color: .green,
        title: "Shiny New Thing",
        description: "Test out an idea I just came up with",
        completionState: .idea,
        animationTest: .bouncyVStack
    )

    AnimationTestRowView(item: item)
}
