import AnimationComposer
import SwiftUI

/// A view that displays an image with a diagonal wipe effect controlled by a percentage.
///
/// The wipe moves from right to left. A `wipePercentage` of 0.0 shows the full image,
/// while a value of 1.0 completely hides it, revealing the background behind the view.
struct DiagonalWipeImageView: View {
    /// The image to display.
    let image: Image

    let backgroundColor: Color?

    /// The completion percentage of the wipe, ranging from 0.0 (fully visible) to 1.0 (fully hidden).
    var wipePercentage: CGFloat

    /// Horizontal offset for the image content within the view (for parallax effects).
    var imageOffset: CGFloat = 0

    /// A configurable percentage of the view's width to define the diagonal's slant.
    /// A value of 0.2 means the horizontal part of the slant is 20% of the view's width.
    let slantPercentage: CGFloat = 0.2

    var body: some View {
        GeometryReader { geometry in
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: geometry.size.width, height: geometry.size.height)
                .offset(x: imageOffset) // Apply offset before clipping
                .background(backgroundColor ?? .clear)
                .clipped() // Ensures the image doesn't bleed outside the frame.
                .mask {
                    DiagonalWipeMask(
                        wipePercentage: wipePercentage,
                        slant: geometry.size.width * slantPercentage
                    )
                }
        }
    }
}

/// A shape that creates a path for the visible area of the image during the wipe effect.
///
/// The shape is a polygon that covers the left portion of the view, with its right
/// edge being a diagonal line that moves from right to left based on the `wipePercentage`.
private struct DiagonalWipeMask: Shape {
    /// The percentage of the wipe, from 0.0 (fully visible) to 1.0 (fully hidden).
    var wipePercentage: CGFloat
    
    /// The horizontal distance that creates the diagonal slant.
    var slant: CGFloat

    /// SwiftUI animates changes to this path automatically if the `wipePercentage` is changed within an animation block.
    func path(in rect: CGRect) -> Path {
        var path = Path()

        // The total distance the wipe must travel is the width of the view plus the slant,
        // ensuring the diagonal edge starts and ends completely off-screen.
        let totalWipeDistance = rect.width + slant
        
        // Calculate the current horizontal position of the wipe effect.
        let currentWipePosition = totalWipeDistance * wipePercentage

        // Determine the x-coordinates for the top and bottom of the moving diagonal line.
        // We calculate from the right edge to make the wipe move from right to left.
        let topWipeX = rect.width - currentWipePosition
        let bottomWipeX = (rect.width + slant) - currentWipePosition

        // Define the polygon for the visible area.
        path.move(to: .zero) // Top-left corner
        path.addLine(to: CGPoint(x: topWipeX, y: 0)) // Dynamic top-right point
        path.addLine(to: CGPoint(x: bottomWipeX, y: rect.height)) // Dynamic bottom-right point
        path.addLine(to: CGPoint(x: 0, y: rect.height)) // Bottom-left corner
        path.closeSubpath()

        return path
    }
}
