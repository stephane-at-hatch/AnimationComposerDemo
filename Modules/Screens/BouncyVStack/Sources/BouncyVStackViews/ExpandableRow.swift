//
//  ExpandableRow.swift
//  BouncyVStack
//
//  Created by Stephane Magne
//

import SwiftUI

struct ExpandableRow<Detail: View>: View {
    let systemImage: String
    let title: String
    let subtitle: String
    @ViewBuilder let detail: () -> Detail

    @State private var isExpanded = false
    @State private var detailHeight: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.title2)
                    .foregroundStyle(.secondary)
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body)
                        .fontWeight(.medium)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.down")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.tertiary)
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.bouncy(duration: 0.3, extraBounce: 0.05)) {
                    isExpanded.toggle()
                }
            }

            // Clipped container that grows to reveal content
            VStack {
                detail()
                    .padding(.top, 4)
                    .padding(.bottom, 12)
                    .padding(.leading, 44)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        GeometryReader { geo in
                            Color.clear
                                .onAppear { detailHeight = geo.size.height }
                                .onChange(of: geo.size.height) { _, new in detailHeight = new }
                        }
                    )
            }
            .frame(height: isExpanded ? detailHeight : 0, alignment: .top)
            .clipped()
        }
        .padding(10)
        .foregroundStyle(.white)
        .background(.red.mix(with: .black, by: 0.5), in: RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    VStack {
        ExpandableRow(
            systemImage: "wand.and.stars",
            title: "Magic Animation",
            subtitle: "Particle effects with spring physics"
        ) {
            VStack(alignment: .leading, spacing: 8) {
                Text("This animation combines multiple particle emitters with spring-based motion curves for a fluid, organic feel.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Label("Completed Jan 15", systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.green)
            }
        }
        .padding(.horizontal)
        Spacer()
    }
}

