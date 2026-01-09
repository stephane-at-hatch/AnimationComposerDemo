//
//  FlipView.swift
//  AnimationExamples
//
//  Created by Stephane Magne
//

import AnimationComposer
import SwiftUI

struct FlipView<F: View, B: View>: View {
    
    enum Axis {
        case horizontal
        case vertical
    }
    
    let progress: Double
    
    private var rotation: Angle { .degrees(180 * progress) }
    
    private var backRotation: Angle { rotation - .degrees(180) }
    
    let frontView: F
    
    let backView: B
    
    let axis: Axis

    let perspective: Double

    init(
        frontView: F,
        backView: B,
        axis: Axis = .horizontal,
        perspective: Double = 1.0,
        progress: Double
    ) {
        self.frontView = frontView
        self.backView = backView
        self.axis = axis
        self.progress = progress
        self.perspective = perspective
    }
    
    var body: some View {
        ZStack {
            backView
                .rotation3DEffect(backRotation, axis: axis.axis3D, perspective: perspective)
                .opacity(normalizedBackDegrees > -90 || normalizedBackDegrees < 90 ? 1 : 0)
            
            frontView
                .rotation3DEffect(rotation, axis: axis.axis3D, perspective: perspective)
                .opacity(normalizedDegrees < 90 || normalizedDegrees > 270 ? 1 : 0)
        }
    }
    
    private var normalizedDegrees: Double { rotation.degrees.truncatingRemainder(dividingBy: 360) }
    
    private var normalizedBackDegrees: Double { backRotation.degrees.truncatingRemainder(dividingBy: 360) }
}

private extension FlipView.Axis {
    var axis3D: (x: CGFloat, y: CGFloat, z: CGFloat) {
        switch self {
        case .horizontal:
            (x: 0, y: 1, z: 0)
        case .vertical:
            (x: 1, y: 0, z: 0)
        }
    }
}
