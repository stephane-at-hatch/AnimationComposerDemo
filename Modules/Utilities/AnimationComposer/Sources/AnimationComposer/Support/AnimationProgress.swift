//
//  AnimationProgress.swift
//  AnimationComposer
//
//  Created by Stephane Magne
//

import SwiftUI

// MARK: - Animation Progress Handle

/// A handle that provides control over animated progress.
///
/// Use `value` for programmatic animations:
/// ```
/// withAnimation(.linear(duration: 4)) {
///     progress.value.wrappedValue = 1
/// }
/// ```
///
/// Call `cancel()` to stop any running animation and allow direct manipulation:
/// ```
/// progress.cancel()
/// progress.value.wrappedValue = 0.5
/// ```
///
/// Or use `interactiveValue` which automatically cancels on write:
/// ```
/// Slider(value: progress.interactiveValue, in: 0...1)
/// ```
///
/// For `AnimationComposer`, use the built-in animation helpers:
/// ```
/// progress.animateToNextStop()
/// progress.animateToEnd(rate: 0.5)
/// ```
public struct AnimationProgress {
    /// Binding to the animated progress value (0...1)
    public let value: Binding<Double>

    /// Binding that automatically cancels any running animation when written to
    public let interactiveValue: Binding<Double>

    /// Cancels any running animation, allowing direct manipulation
    public let cancel: () -> Void

    /// Optional reference to AnimationComposer for stop-based navigation
    private let composer: AnimationComposer

    // MARK: - Initializers

    public init(value: Binding<Double>, interactiveValue: Binding<Double>, cancel: @escaping () -> Void, composer: AnimationComposer) {
        self.value = value
        self.interactiveValue = interactiveValue
        self.cancel = cancel
        self.composer = composer
    }

    // MARK: - AnimationComposer Helpers

    /// Animates to the next stop.
    /// - Parameters:
    ///   - rate: Playback rate relative to `totalDuration` (1.0 = normal speed, 0.5 = half speed, 2.0 = double speed)
    ///   - curve: Animation curve (defaults to easeInOut)
    ///   - completion: Called when animation completes
    public func animateToNextStop(
        rate: Double = 1.0,
        curve: AnimationCurve = .easeInOut,
        completion: @escaping () -> Void = {}
    ) {
        let currentIndex = composer.currentStopIndex
        guard currentIndex < composer.stops.count - 1 else {
            completion()
            return
        }

        let nextStop = composer.stops[currentIndex + 1]
        let distance = nextStop - value.wrappedValue
        let baseDuration = distance * composer.totalDuration
        let actualDuration = baseDuration / rate

        withAnimation(curve.animation(duration: actualDuration), {
            value.wrappedValue = nextStop
        }, completion: completion)
    }

    /// Animates to the previous stop.
    /// - Parameters:
    ///   - rate: Playback rate relative to `totalDuration` (1.0 = normal speed, 0.5 = half speed, 2.0 = double speed)
    ///   - curve: Animation curve (defaults to easeInOut)
    ///   - completion: Called when animation completes
    public func animateToPreviousStop(
        rate: Double = 1.0,
        curve: AnimationCurve = .easeInOut,
        completion: @escaping () -> Void = {}
    ) {
        let currentIndex = composer.currentStopIndex
        guard currentIndex > 0 else {
            completion()
            return
        }

        let previousStop = composer.stops[currentIndex - 1]
        let distance = value.wrappedValue - previousStop
        let baseDuration = distance * composer.totalDuration
        let actualDuration = baseDuration / rate

        withAnimation(curve.animation(duration: actualDuration), {
            value.wrappedValue = previousStop
        }, completion: completion)
    }

    /// Animates to a specific stop by index.
    /// - Parameters:
    ///   - index: The stop index (0 to stops.count - 1)
    ///   - rate: Playback rate relative to `totalDuration` (1.0 = normal speed, 0.5 = half speed, 2.0 = double speed)
    ///   - curve: Animation curve (defaults to easeInOut)
    ///   - completion: Called when animation completes
    public func animateToStop(
        at index: Int,
        rate: Double = 1.0,
        curve: AnimationCurve = .easeInOut,
        completion: @escaping () -> Void = {}
    ) {
        guard index >= 0 && index < composer.stops.count else {
            completion()
            return
        }

        let targetStop = composer.stops[index]
        let distance = abs(targetStop - value.wrappedValue)
        let baseDuration = distance * composer.totalDuration
        let actualDuration = baseDuration / rate

        withAnimation(curve.animation(duration: actualDuration), {
            value.wrappedValue = targetStop
        }, completion: completion)
    }

    /// Animates from the current progress to the end (progress = 1.0).
    /// - Parameters:
    ///   - rate: Playback rate relative to `totalDuration` (1.0 = normal speed, 0.5 = half speed, 2.0 = double speed)
    ///   - curve: Animation curve (defaults to linear for smooth playthrough)
    ///   - completion: Called when animation completes
    public func animateToEnd(
        rate: Double = 1.0,
        curve: AnimationCurve = .linear,
        completion: @escaping () -> Void = {}
    ) {
        let distance = 1.0 - value.wrappedValue
        guard distance > 0 else {
            completion()
            return
        }

        let baseDuration = distance * composer.totalDuration
        let actualDuration = baseDuration / rate

        withAnimation(curve.animation(duration: actualDuration), {
            value.wrappedValue = 1.0
        }, completion: completion)
    }

    /// Animates from the current progress to the beginning (progress = 0.0).
    /// - Parameters:
    ///   - rate: Playback rate relative to `totalDuration` (1.0 = normal speed, 0.5 = half speed, 2.0 = double speed)
    ///   - curve: Animation curve (defaults to linear for smooth playthrough)
    ///   - completion: Called when animation completes
    public func animateToStart(
        rate: Double = 1.0,
        curve: AnimationCurve = .linear,
        completion: @escaping () -> Void = {}
    ) {
        let distance = value.wrappedValue
        guard distance > 0 else {
            completion()
            return
        }

        let baseDuration = distance * composer.totalDuration
        let actualDuration = baseDuration / rate

        withAnimation(curve.animation(duration: actualDuration), {
            value.wrappedValue = 0.0
        }, completion: completion)
    }
}

// MARK: - Animation Curve

/// A curve type that can create an Animation with a specific duration.
public enum AnimationCurve {
    case linear
    case easeIn
    case easeOut
    case easeInOut
    /// Custom animation builder. Receives the calculated duration based on rate and distance.
    case custom((TimeInterval) -> Animation)

    public func animation(duration: TimeInterval) -> Animation {
        switch self {
        case .linear:
            return .linear(duration: duration)
        case .easeIn:
            return .easeIn(duration: duration)
        case .easeOut:
            return .easeOut(duration: duration)
        case .easeInOut:
            return .easeInOut(duration: duration)
        case .custom(let builder):
            return builder(duration)
        }
    }
}

