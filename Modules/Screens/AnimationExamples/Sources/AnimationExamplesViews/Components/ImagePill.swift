//
//  ImagePill.swift
//  AnimationExamples
//
//  Created by Stephane Magne
//

import SwiftUI

struct ImagePill: View {
    
    enum Size {
        case small
        case medium
        case large
    }
    
    let systemImageName: String
    
    let pillColor: Color
    
    let size: Size
    
    init(imageName: String, color: Color = .blue, size: Size = .medium) {
        self.systemImageName = imageName
        self.pillColor = color
        self.size = size
    }
    
    var body: some View {
        ZStack {
            Capsule()
                .fill(pillColor)
                .size(size.frameSize)
            
            Image(systemName: systemImageName)
                .font(.system(size: size.fontSize))
                .opacity(0.6)
        }
    }
}

private extension ImagePill.Size {
    
    var frameSize: CGSize {
        switch self {
        case .small:
            CGSize(width: 180, height: 40)
        case .medium:
            CGSize(width: 270, height: 60)
        case .large:
            CGSize(width: 360, height: 80)
        }
    }
    
    var fontSize: CGFloat {
        switch self {
        case .small:
            24
        case .medium:
            36
        case .large:
            48
        }
    }
}

extension View {
    
    func size(_ size: CGSize) -> some View {
        self.frame(width: size.width, height: size.height)
    }
}

#Preview {
    ImagePill(imageName: "xmark", color: .blue)
}

