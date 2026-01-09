//
//  AnimationSegment.swift
//  AnimationComposer
//
//  Created by Stephane Magne
//

import SwiftUI

public protocol AnimationSegmentDelegate: AnyObject {

    func segmentDidUpdate(_ segment: AnimationSegment, percentage: Double)
}

@Observable
public final class AnimationSegment {

    // config

    /// The fraction of the total timeline this segment occupies (endOffset - startOffset)
    public let fractionalPercentage: Double

    public let curve: EasingCurve

    /// Absolute start position in the parent timeline (0...1)
    public let startOffset: Double

    /// Absolute end position in the parent timeline (0...1)
    public let endOffset: Double

    public weak var delegate: AnimationSegmentDelegate?

    // state

    private var _linearProgress: Double = 0

    /// Linear progress within this segment's bounds (0→1)
    public var linearProgress: Double {
        get { _linearProgress }
        set {
            updateLocalProgress(newValue, quietly: false)
        }
    }
    
    /// Progress with the easing curve applied (0→1) — use this for animations
    public private(set) var progress: Double = 0
    
    // MARK: - Substages
    
    private var substages: [AnimationSegment] = []

    // MARK: - Enter/Main/Exit Substages
    
    /// Substage for the enter phase (content appearing at the start of this segment).
    /// Only available if this segment was configured with enter > 0.
    public private(set) var enterSubstage: AnimationSegment?

    /// Substage for the main phase (content fully visible).
    /// Only available if this segment was configured with segmentConfiguration.
    public private(set) var mainSubstage: AnimationSegment?

    /// Substage for the exit phase (content disappearing at the end of this segment).
    /// Only available if this segment was configured with exit > 0.
    public private(set) var exitSubstage: AnimationSegment?

    // MARK: - Initializers
    
    /// Creates a segment with explicit start and end positions in the timeline.
    public init(start: Double,
         end: Double,
         curve: EasingCurve = .easeInOut) {
        self.startOffset = start
        self.endOffset = end
        self.fractionalPercentage = end - start
        self.curve = curve
    }

    /// Creates a segment with a fractional percentage (for sequential, non-overlapping segments).
    /// The startOffset and endOffset are set to 0 and 1, meaning they span the full range
    /// and will be positioned by the parent AnimationComposer.
    public init(fractionalPercentage: TimeInterval,
         curve: EasingCurve = .easeInOut,
         startOffset: Double = 0,
         endOffset: Double = 1) {
        self.fractionalPercentage = fractionalPercentage
        self.curve = curve
        self.startOffset = startOffset
        self.endOffset = endOffset
    }
    
    // MARK: - Configuration
    
    /// Configures enter/main/exit substages based on the provided configuration.
    ///
    /// This is called by AnimationComposer after calculating the actual segment boundaries.
    ///
    /// - Parameters:
    ///   - enterRange: The normalized range (0...1) within this segment for the enter phase
    ///   - mainRange: The normalized range (0...1) within this segment for the main phase
    ///   - exitRange: The normalized range (0...1) within this segment for the exit phase
    ///   - configuration: The segment configuration with curves
    public func configureSubstages(
        enterRange: ClosedRange<Double>?,
        mainRange: ClosedRange<Double>,
        exitRange: ClosedRange<Double>?,
        configuration: SegmentConfiguration
    ) {
        // Create enter substage if we have an enter range
        if let enterRange = enterRange, enterRange.lowerBound < enterRange.upperBound {
            enterSubstage = observer(
                with: configuration.enterCurve,
                from: enterRange.lowerBound,
                to: enterRange.upperBound
            )
        }
        
        // Always create main substage
        mainSubstage = observer(
            with: configuration.mainCurve,
            from: mainRange.lowerBound,
            to: mainRange.upperBound
        )
        
        // Create exit substage if we have an exit range
        if let exitRange = exitRange, exitRange.lowerBound < exitRange.upperBound {
            exitSubstage = observer(
                with: configuration.exitCurve,
                from: exitRange.lowerBound,
                to: exitRange.upperBound
            )
        }
    }
}

extension AnimationSegment {

    /// Creates an observer substage that tracks a portion of this segment's progress.
    ///
    /// - Parameters:
    ///   - curve: The easing curve to apply to the substage's progress
    ///   - start: Start position within parent (0...1)
    ///   - end: End position within parent (0...1)
    /// - Returns: A substage that tracks the specified range
    public func observer(with curve: EasingCurve = .easeInOut, from start: Double, to end: Double) -> AnimationSegment {
        guard start >= 0,
              end <= 1,
              end > start else {
            fatalError("Asking for invalid animation phase, from \(start) to \(end).")
        }

        if let existing = substages.first(where: { $0.curve == curve && $0.startOffset == start && $0.endOffset == end }) {
            return existing
        } else {
            let segment = AnimationSegment(fractionalPercentage: fractionalPercentage, curve: curve, startOffset: start, endOffset: end)
            segment.delegate = self
            substages.append(segment)
            return segment
        }
    }
}

extension AnimationSegment {

    public func updateLocalProgress(_ updatedProgress: Double, quietly: Bool) {
        guard updatedProgress != _linearProgress else { return }
        _linearProgress = updatedProgress
        
        // localProgress is already normalized 0→1 for this segment, so duration is 1.0
        progress = curve.calculate(for: linearProgress, duration: 1.0)

        for substage in self.substages {
            let trimmedProgress = trimmedProgress(linearProgress, from: substage.startOffset, to: substage.endOffset)
            substage.updateLocalProgress(trimmedProgress, quietly: true)
        }

        if quietly == false {
            delegate?.segmentDidUpdate(self, percentage: _linearProgress)
        }
    }
}

private extension AnimationSegment {

    func trimmedProgress(_ value: Double, from start: Double, to end: Double) -> Double {
        if value < start {
            return 0
        } else if value > end {
            return 1
        } else {
            return (value - start) / (end - start)
        }
    }
}

extension AnimationSegment: AnimationSegmentDelegate {

    public func segmentDidUpdate(_ substage: AnimationSegment, percentage: Double) {
        let start = substage.startOffset
        let relativeProgress = percentage * (substage.endOffset - substage.startOffset)
        let updatedProgress = start + relativeProgress
        delegate?.segmentDidUpdate(self, percentage: updatedProgress)
    }
}
