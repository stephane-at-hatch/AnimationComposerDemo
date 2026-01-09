//
//  RevealingStack.swift
//  BouncyVStack
//
//  Created by Stephane Magne
//

import SwiftUI

struct RevealingStack<Data: RandomAccessCollection, Content: View>: View where Data.Element: Identifiable {
    let data: Data
    let content: (Data.Element) -> Content

    init(_ data: Data, @ViewBuilder content: @escaping (Data.Element) -> Content) {
        self.data = data
        self.content = content
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(data.enumerated()), id: \.element.id) { index, element in
                content(element)
                    .zIndex(Double(data.count - index)) // earlier items stack on top
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .top),
                            removal: .opacity
                        )
                    )
            }
        }
    }
}

struct RevealingStackDemo: View {
    @State private var items: [DemoItem] = [
        DemoItem(title: "First")
    ]

    var body: some View {
        VStack {
            RevealingStack(items) { item in
                DemoRow(title: item.title)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
            }

            Spacer()

            Button("Add Next") {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.65)) {
                    items.append(DemoItem(title: "Item \(items.count + 1)"))
                }
            }
            .buttonStyle(.borderedProminent)
            .padding()
        }
    }
}

public struct DemoItem: Identifiable, Equatable {
    public let id = UUID()
    public let title: String

    public init(title: String) {
        self.title = title
    }
}

struct DemoRow: View {
    let title: String

    var body: some View {
        ExpandableRow(
            systemImage: "star.fill",
            title: title,
            subtitle: "nothing to see here",
            detail: {
                Text("Additional Secret Detail!")
                    .frame(height: 40)
            }
        )
    }
}

// MARK: - Helpers

extension Color {
    func mix(with other: Color, by fraction: Double) -> Color {
        let clampedFraction = max(0, min(1, fraction))

        let components1 = rgbaComponents
        let components2 = other.rgbaComponents

        return Color(
            red: components1.red + (components2.red - components1.red) * clampedFraction,
            green: components1.green + (components2.green - components1.green) * clampedFraction,
            blue: components1.blue + (components2.blue - components1.blue) * clampedFraction,
            opacity: components1.opacity + (components2.opacity - components1.opacity) * clampedFraction
        )
    }

    private var rgbaComponents: (red: Double, green: Double, blue: Double, opacity: Double) {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var opacity: CGFloat = 0

        #if canImport(UIKit)
        UIColor(self).getRed(&red, green: &green, blue: &blue, alpha: &opacity)
        #elseif canImport(AppKit)
        NSColor(self).usingColorSpace(.deviceRGB)?.getRed(&red, green: &green, blue: &blue, alpha: &opacity)
        #endif

        return (Double(red), Double(green), Double(blue), Double(opacity))
    }
}

// MARK: - Preview

#Preview {
    ScrollView {
        RevealingStackDemo()
    }
}
