//
//  EasingCurve.swift
//  AnimationComposer
//
//  Created by Stephane Magne
//

import Foundation

public enum EasingCurve: Equatable {
    case linear
    case easeIn
    case easeOut
    case easeInOut

    // go to https://cubic-bezier.com to build curve values
    case cubicBezier(CGFloat, CGFloat, CGFloat, CGFloat)
}

// MARK: - Calculate

public extension EasingCurve {

    func calculate(for interval: TimeInterval, duration: CGFloat = 1.0) -> CGFloat {
        switch self {
        case .linear:
            return linear(interval, duration)
        case .easeIn:
            return easeInValue(interval, duration)
        case .easeOut:
            return easeOutValue(interval, duration)
        case .easeInOut:
            return easeInEaseOutValue(interval, duration)
        case .cubicBezier(let p1x, let p1y, let p2x, let p2y):
            return cubicBezierValue(interval, duration, p1x, p1y, p2x, p2y)
        }
    }
}

// MARK: - Calculation Functions

private extension EasingCurve {

    func linear(_ interval: TimeInterval, _ duration: TimeInterval) -> CGFloat {
        return CGFloat(interval / duration)
    }
    
    func easeInValue(_ interval: TimeInterval, _ duration: TimeInterval) -> CGFloat {
        let time = CGFloat(interval / duration)
        return time * time
    }
    
    func easeOutValue(_ interval: TimeInterval, _ duration: TimeInterval) -> CGFloat {
        let time = CGFloat(interval / duration)
        return time * (2 - time)
    }

    func easeInEaseOutValue(_ interval: TimeInterval, _ duration: TimeInterval) -> CGFloat {
        let time = CGFloat(interval / duration)
        let square = time * time
        return square / (2.0 * (square - time) + 1.0)
    }

    func chatGPTEaseInOutValue(_ interval: TimeInterval, _ duration: TimeInterval) -> CGFloat {
        let time = CGFloat(interval / duration)
        if time < 0.5 {
            return 2 * time * time
        } else {
            return -1 + (4 - 2 * time) * time
        }
    }
    
    func cubicBezierValue(_ interval: TimeInterval, _ duration: TimeInterval, _ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) -> CGFloat {
        // p0 always = (0, 0)
        let y0: CGFloat = 0

        // p3 always = (1, 1)
        let y3: CGFloat = 1

        let t = CGFloat(interval / duration)

        return pow(1 - t, 3) * y0 +
               3 * pow(1 - t, 2) * t * y1 +
               3 * (1 - t) * pow(t, 2) * y2 +
               pow(t, 3) * y3
    }
}
