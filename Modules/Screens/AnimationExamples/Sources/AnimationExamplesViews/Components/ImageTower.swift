//
//  ImageTower.swift
//  AnimationExamples
//
//  Created by Stephane Magne
//

import SwiftUI

struct ImageTower: View {
    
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

private extension ImageTower.Size {
    
    var frameSize: CGSize {
        switch self {
        case .small:
            CGSize(width: 40, height: 180)
        case .medium:
            CGSize(width: 60, height: 270)
        case .large:
            CGSize(width: 80, height:360)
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

#Preview {
    ImageTower(imageName: "xmark", color: .blue)
}

