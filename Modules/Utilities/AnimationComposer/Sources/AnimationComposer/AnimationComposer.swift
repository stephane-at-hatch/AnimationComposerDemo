//
//  AnimationComposer.swift
//  AnimationComposer
//
//  Created by Stephane Magne
//

import SwiftUI

@Observable
public final class AnimationComposer {

    // MARK: - Config
    
    /// The segments between stops.
    /// For N segments, there are N+1 stops (including start at 0 and end at 1).
    public let segments: [AnimationSegment]

    /// The logical stop points (resting progress values).
    /// These are the points where content is fully visible and stable.
    /// For N segments, returns N+1 stops: [0, ..., 1]
    public let stops: [Double]

    /// The index of the current stop (0 to stops.count - 1)
    public var currentStopIndex: Int {
        for (index, stop) in stops.enumerated().reversed() {
            if linearProgress >= stop - 0.0001 {
                return index
            }
        }
        return 0
    }
    
    /// The intended total duration of the animation sequence.
    /// Use this when animating manually, e.g.: `withAnimation(.linear(duration: suite.totalDuration)) { ... }`
    public let totalDuration: TimeInterval

    /// Whether segments have explicit positions (overlapping) or are sequential
    private let usesExplicitPositions: Bool
    
    // MARK: - State

    private var _linearProgress: Double = 0

    /// The overall progress of the suite (0→1)
    public var linearProgress: Double {
        get { _linearProgress }
        set {
            guard newValue != _linearProgress else { return }
            _linearProgress = newValue
            updateSegmentProgress()
        }
    }
    
    /// Creates a composer with explicit stop positions and segment configurations.
    ///
    /// This is the designated initializer providing full control over the timeline.
    /// Stops define the resting points, and each segment describes its position
    /// and behavior on the timeline.
    ///
    /// - Parameters:
    ///   - stops: The progress values (0...1) where the animation rests.
    ///            Must start with 0, end with 1, and be in ascending order.
    ///   - segments: Configuration for each segment. Must have exactly `stops.count - 1` elements.
    ///   - totalDuration: Total animation duration in seconds.
    public init(stops: [Double], segments: [SegmentConfiguration], totalDuration: TimeInterval) {
        precondition(stops.count >= 2, "Must have at least 2 stops (start and end)")
        precondition(stops.first == 0, "First stop must be 0")
        precondition(stops.last == 1, "Last stop must be 1")
        precondition(zip(stops, stops.dropFirst()).allSatisfy { $0 < $1 }, "Stops must be strictly ascending")
        precondition(!segments.isEmpty, "Must have at least 1 segment")
        precondition(totalDuration > 0, "Total duration must be positive")

        for config in segments {
            precondition(config.start >= 0 && config.end <= 1 && config.start < config.end,
                         "Segment start/end must satisfy 0 <= start < end <= 1")
            precondition(config.enter + config.exit <= 1,
                         "Enter + exit cannot exceed 1.0")
        }

        self.stops = stops
        self.totalDuration = totalDuration
        self.usesExplicitPositions = true

        // Create AnimationSegment for each configuration
        var createdSegments: [AnimationSegment] = []

        for config in segments {
            let segment = AnimationSegment(start: config.start, end: config.end, curve: config.mainCurve)

            // Configure enter/main/exit substages
            let enterEndLocal = config.enter
            let exitStartLocal = 1.0 - config.exit

            let enterRange: ClosedRange<Double>? = enterEndLocal > 0.0001 ? 0.0...enterEndLocal : nil
            let mainRange = enterEndLocal...exitStartLocal
            let exitRange: ClosedRange<Double>? = exitStartLocal < 0.9999 ? exitStartLocal...1.0 : nil

            segment.configureSubstages(
                enterRange: enterRange,
                mainRange: mainRange,
                exitRange: exitRange,
                configuration: config
            )

            createdSegments.append(segment)
        }

        self.segments = createdSegments
        createdSegments.forEach { $0.delegate = self }
    }}

// MARK: - Private Helpers

private extension AnimationComposer {

    func length(of segment: AnimationSegment) -> Double {
        return totalDuration * segment.fractionalPercentage
    }

    var currentSegmentIndex: Int {
        if usesExplicitPositions {
            // For overlapping segments, find the first that contains current progress
            for (offset, segment) in segments.enumerated() {
                if linearProgress >= segment.startOffset && linearProgress < segment.endOffset {
                    return offset
                }
            }
            return segments.count - 1
        } else {
            // Sequential segments
            var remainingProgress = linearProgress

            for (offset, segment) in segments.enumerated() {
                if remainingProgress < segment.fractionalPercentage {
                    return offset
                } else {
                    remainingProgress -= segment.fractionalPercentage
                }
            }
            return segments.count - 1
        }
    }

    func startProgress(forSegmentIndex index: Int) -> Double {
        if usesExplicitPositions {
            return segments[index].startOffset
        } else {
            if index == 0 {
                return 0
            } else {
                return segments.prefix(index).reduce(0, { $0 + $1.fractionalPercentage })
            }
        }
    }

    func endProgress(forSegmentIndex index: Int) -> Double {
        if usesExplicitPositions {
            return segments[index].endOffset
        } else {
            if index == segments.count - 1 {
                return 1
            } else {
                let prefixCount = min(max(0, index + 1), segments.count)
                return segments.prefix(prefixCount).reduce(0, { $0 + $1.fractionalPercentage })
            }
        }
    }

    func updateSegmentProgress() {
        if usesExplicitPositions {
            // Overlapping segments - each calculates its own progress independently
            for segment in segments {
                let start = segment.startOffset
                let end = segment.endOffset

                if linearProgress < start {
                    segment.updateLocalProgress(0, quietly: true)
                } else if linearProgress > end {
                    segment.updateLocalProgress(1, quietly: true)
                } else {
                    let percentage = (linearProgress - start) / (end - start)
                    segment.updateLocalProgress(percentage, quietly: true)
                }
            }
        } else {
            // Sequential segments
            for (offset, segment) in segments.enumerated() {
                let start = startProgress(forSegmentIndex: offset)
                if linearProgress < start {
                    segment.updateLocalProgress(0, quietly: true)
                } else if linearProgress > start + segment.fractionalPercentage {
                    segment.updateLocalProgress(1, quietly: true)
                } else {
                    let percentage = (linearProgress - start) / segment.fractionalPercentage
                    segment.updateLocalProgress(percentage, quietly: true)
                }
            }
        }
    }
}

// MARK: - AnimationSegmentDelegate

extension AnimationComposer: AnimationSegmentDelegate {

    public func segmentDidUpdate(_ segment: AnimationSegment, percentage: Double) {
        guard let index = segments.firstIndex(where: { $0 === segment }) else {
            assertionFailure("We should never receive an unknown segment")
            return
        }
        
        if usesExplicitPositions {
            let start = segment.startOffset
            let relativePercentage = percentage * (segment.endOffset - segment.startOffset)
            linearProgress = start + relativePercentage
        } else {
            let start = startProgress(forSegmentIndex: index)
            let relativePercentage = percentage * segment.fractionalPercentage
            linearProgress = start + relativePercentage
        }
    }
}

// MARK: - EasingCurve Animation Helper

private extension EasingCurve {

    func animation(duration: Double) -> Animation {
        switch self {
        case .linear:
            return .linear(duration: duration)
        case .easeIn:
            return .easeIn(duration: duration)
        case .easeOut:
            return .easeOut(duration: duration)
        case .easeInOut:
            return .easeInOut(duration: duration)
        case .cubicBezier(let p1x, let p1y, let p2x, let p2y):
            return .timingCurve(p1x, p1y, p2x, p2y, duration: duration)
        }
    }
}
