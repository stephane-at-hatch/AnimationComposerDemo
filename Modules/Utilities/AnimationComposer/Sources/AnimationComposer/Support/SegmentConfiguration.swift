//
//  SegmentConfiguration.swift
//  AnimationComposer
//
//  Created by Stephane Magne
//

import Foundation

/// Configuration for a segment with optional enter/exit overlap periods.
///
/// Enter and exit values represent the portion of the segment dedicated to
/// content appearing (enter) and disappearing (exit).
///
/// Example: With 3 equal segments and 0.2 enter/exit:
/// - Each segment dedicates 20% to enter, 60% to main, 20% to exit
public struct SegmentConfiguration {
    /// Start position in the timeline (0...1)
    public let start: Double

    /// End position in the timeline (0...1)
    public let end: Double

    /// Portion of this segment for content entering (0...1)
    public let enter: Double

    /// Portion of this segment for content exiting (0...1)
    public let exit: Double

    /// Easing curve for the enter substage
    public let enterCurve: EasingCurve

    /// Easing curve for the main substage
    public let mainCurve: EasingCurve

    /// Easing curve for the exit substage
    public let exitCurve: EasingCurve

    public init(
        start: Double,
        end: Double,
        enter: Double = 0,
        exit: Double = 0,
        enterCurve: EasingCurve = .easeInOut,
        mainCurve: EasingCurve = .easeInOut,
        exitCurve: EasingCurve = .easeInOut
    ) {
        self.start = start
        self.end = end
        self.enter = max(0, enter)
        self.exit = max(0, exit)
        self.enterCurve = enterCurve
        self.mainCurve = mainCurve
        self.exitCurve = exitCurve
    }
}
