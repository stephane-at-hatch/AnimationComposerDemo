//
//  ComposedAnimationView.swift
//  AnimationComposer
//
//  Created by Stephane Magne
//

import SwiftUI

/// A container that either drives its own animation timeline or defers to an external segment.
///
/// When `drivingSegment` is nil, wraps content in `AnimationProgressView` and provides
/// an `AnimationProgress` handle for playback control.
///
/// When `drivingSegment` is provided, syncs the composer's progress to the segment
/// and passes `nil` for the progress handle — the parent owns playback.
///
/// ```swift
/// ComposedAnimationView(composer, drivingSegment: drivingSegment) { progress in
///     MyAnimatedContent()
///     if let progress {
///         DebugControls(progress: progress)
///     }
/// }
/// ```
public struct ComposedAnimationView<Content: View>: View {

    @State private var composer: AnimationComposer
    private let drivingSegment: AnimationSegment?
    private let content: (AnimationProgress?) -> Content

    public init(
        _ composer: AnimationComposer,
        drivingSegment: AnimationSegment? = nil,
        @ViewBuilder content: @escaping (AnimationProgress?) -> Content
    ) {
        self._composer = State(initialValue: composer)
        self.drivingSegment = drivingSegment
        self.content = content
    }

    public var body: some View {
        if let drivingSegment {
            let _ = (composer.linearProgress = drivingSegment.linearProgress)
            content(nil)
        } else {
            AnimationProgressView(composer) { progress in
                content(progress)
            }
        }
    }
}
