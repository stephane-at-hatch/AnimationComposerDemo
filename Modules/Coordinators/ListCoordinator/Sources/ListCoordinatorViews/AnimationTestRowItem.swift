//
//  AnimationTestRowItem.swift
//  ListCoordinator
//
//  Created by Stephane Magne
//

import SwiftUI

public enum AnimationTestCompletionState: Equatable {
    case idea
    case wip
    case completed
}

public struct AnimationTestRowItem: Equatable, Identifiable {
    public var id: Int { animationTest.rawValue }

    let systemImage: String
    let color: Color
    let title: String
    let description: String
    let completionState: AnimationTestCompletionState
    let animationTest: AnimationTest

    public init(
        systemImage: String,
        color: Color,
        title: String,
        description: String,
        completionState: AnimationTestCompletionState,
        animationTest: AnimationTest
    ) {
        self.systemImage = systemImage
        self.color = color
        self.title = title
        self.description = description
        self.completionState = completionState
        self.animationTest = animationTest
    }}
