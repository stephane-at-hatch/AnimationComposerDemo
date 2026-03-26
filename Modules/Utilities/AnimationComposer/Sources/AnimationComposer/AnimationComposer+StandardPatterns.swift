//
//  AnimationComposer+StandardPatterns.swift
//  AnimationComposer
//
//  Created by Stephane Magne
//

import SwiftUI

public extension AnimationComposer {

    public struct Range {
        public let start: Double
        public let end: Double
        public let curve: EasingCurve

        public init(
            start: Double,
            end: Double,
            curve: EasingCurve = .easeInOut
        ) {
            self.start = start
            self.end = end
            self.curve = curve
        }
    }

    /// Creates a composer with evenly spaced stops and uniform overlap.
    ///
    /// - Parameters:
    ///   - segmentCount: Number of segments
    ///   - overlap: Overlap amount relative to each segment's duration (0...1)
    ///   - curve: Easing curve for all phases
    ///   - totalDuration: Total animation duration in seconds
    static func evenlySpaced(
        segmentCount: Int,
        overlap: Double = 0,
        curve: EasingCurve = .easeInOut,
        totalDuration: TimeInterval
    ) -> AnimationComposer {
        precondition(segmentCount >= 1, "Must have at least 1 segment")

        let stops = (0...segmentCount).map { Double($0) / Double(segmentCount) }
        let segments = (0..<segmentCount).map { index in
            let start = stops[index]
            let end = stops[index + 1]
            let hasEnter = index > 0
            let hasExit = index < segmentCount - 1
            return SegmentConfiguration(
                start: start,
                end: end,
                enter: hasEnter ? overlap : 0,
                exit: hasExit ? overlap : 0,
                enterCurve: curve,
                mainCurve: curve,
                exitCurve: curve
            )
        }

        return AnimationComposer(stops: stops, segments: segments, totalDuration: totalDuration)
    }

    /// Creates a composer with evenly spaced stops and overlap specified in seconds.
    ///
    /// - Parameters:
    ///   - segmentCount: Number of segments
    ///   - overlapDuration: Overlap time in seconds for enter/exit animations
    ///   - curve: Easing curve for all phases
    ///   - totalDuration: Total animation duration in seconds
    static func evenlySpaced(
        segmentCount: Int,
        overlapDuration: TimeInterval,
        curve: EasingCurve = .easeInOut,
        totalDuration: TimeInterval
    ) -> AnimationComposer {
        let segmentDuration = totalDuration / Double(segmentCount)
        precondition(
            overlapDuration <= segmentDuration,
            "Overlap duration (\(overlapDuration)s) cannot exceed segment duration (\(segmentDuration)s)"
        )

        let overlapPercentage = overlapDuration / segmentDuration
        return .evenlySpaced(
            segmentCount: segmentCount,
            overlap: overlapPercentage,
            curve: curve,
            totalDuration: totalDuration
        )
    }

    /// Creates a composer with segments sized by ratios and uniform overlap.
    ///
    /// - Parameters:
    ///   - ratios: Relative durations of each segment
    ///   - overlap: Overlap amount relative to each segment's duration (0...1)
    ///   - curve: Easing curve for all phases
    ///   - totalDuration: Total animation duration in seconds
    static func withRatios(
        _ ratios: [Double],
        overlap: Double = 0,
        curve: EasingCurve = .easeInOut,
        totalDuration: TimeInterval
    ) -> AnimationComposer {
        precondition(!ratios.isEmpty, "Must have at least one ratio")

        let total = ratios.reduce(0, +)
        var stops: [Double] = [0]
        var cumulative = 0.0
        for ratio in ratios {
            cumulative += ratio / total
            stops.append(cumulative)
        }
        stops[stops.count - 1] = 1.0

        let segmentCount = ratios.count
        let segments = (0..<segmentCount).map { index in
            let start = stops[index]
            let end = stops[index + 1]
            let hasEnter = index > 0
            let hasExit = index < segmentCount - 1
            return SegmentConfiguration(
                start: start,
                end: end,
                enter: hasEnter ? overlap : 0,
                exit: hasExit ? overlap : 0,
                enterCurve: curve,
                mainCurve: curve,
                exitCurve: curve
            )
        }

        return AnimationComposer(stops: stops, segments: segments, totalDuration: totalDuration)
    }

    /// Creates a composer with segments sized by ratios and per-segment configurations.
    ///
    /// - Parameters:
    ///   - ratios: Relative durations of each segment
    ///   - configurations: Configuration for each segment (must match ratios count)
    ///   - totalDuration: Total animation duration in seconds
    static func withRatios(
        _ ratios: [Double],
        configurations: [SegmentConfiguration],
        totalDuration: TimeInterval
    ) -> AnimationComposer {
        precondition(!ratios.isEmpty, "Must have at least one ratio")
        precondition(ratios.count == configurations.count, "Ratios and configurations must have same count")

        let total = ratios.reduce(0, +)
        var stops: [Double] = [0]
        var cumulative = 0.0
        for ratio in ratios {
            cumulative += ratio / total
            stops.append(cumulative)
        }
        stops[stops.count - 1] = 1.0

        return AnimationComposer(stops: stops, segments: configurations, totalDuration: totalDuration)
    }

    /// Creates a composer with overlapping segments and stops derived from segment end points.
    ///
    /// Stops are derived by collecting all unique segment end points, sorted in ascending order,
    /// prefixed with 0.
    ///
    /// - Parameters:
    ///   - ranges: Start and end progress values (0...1) for each segment
    ///   - curve: Easing curve for all segments
    ///   - totalDuration: Total animation duration in seconds
    static func withRanges(
        _ ranges: [(start: Double, end: Double)],
        curve: EasingCurve = .easeInOut,
        totalDuration: TimeInterval
    ) -> AnimationComposer {
        withRanges(
            ranges.map { Range(start: $0.start, end: $0.end, curve: curve) },
            totalDuration: totalDuration
        )
    }

    static func withRanges(
        _ ranges: [Range],
        totalDuration: TimeInterval
    ) -> AnimationComposer {

        precondition(!ranges.isEmpty, "Must have at least one range")

        // Derive stops from segment end points
        var stops: Set<Double> = [0]
        for range in ranges {
            stops.insert(range.end)
        }
        let sortedStops = stops.sorted()

        let segments = ranges.map { range in
            SegmentConfiguration(
                start: range.start,
                end: range.end,
                enter: 0,
                exit: 0,
                enterCurve: range.curve,
                mainCurve: range.curve,
                exitCurve: range.curve
            )
        }

        return AnimationComposer(stops: sortedStops, segments: segments, totalDuration: totalDuration)
    }

    /// Creates a composer for a single continuous animation with multiple overlapping segments.
    ///
    /// Use this when you have one fluid animation from start to finish, but need
    /// multiple segments tracking different portions of the timeline to drive
    /// different aspects of the animation.
    ///
    /// Stops are fixed at [0, 1] — there are no intermediate resting points.
    ///
    /// - Parameters:
    ///   - ranges: Start and end progress values (0...1) for each segment
    ///   - curve: Easing curve for all segments
    ///   - totalDuration: Total animation duration in seconds
    static func continuous(
        ranges: [(start: Double, end: Double)],
        curve: EasingCurve = .easeInOut,
        totalDuration: TimeInterval
    ) -> AnimationComposer {
        continuous(
            ranges: ranges.map { Range(start: $0.start, end: $0.end, curve: curve) },
            totalDuration: totalDuration
        )
    }

    static func continuous(
        ranges: [Range],
        totalDuration: TimeInterval
    ) -> AnimationComposer {
        precondition(!ranges.isEmpty, "Must have at least one range")

        let stops: [Double] = [0, 1]
        let segments = ranges.map { range in
            SegmentConfiguration(
                start: range.start,
                end: range.end,
                enter: 0,
                exit: 0,
                enterCurve: range.curve,
                mainCurve: range.curve,
                exitCurve: range.curve
            )
        }

        return AnimationComposer(stops: stops, segments: segments, totalDuration: totalDuration)
    }
}
