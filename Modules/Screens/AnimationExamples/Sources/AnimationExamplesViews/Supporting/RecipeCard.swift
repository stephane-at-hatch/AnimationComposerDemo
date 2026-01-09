//
//  RecipeCard.swift
//  AnimationExamples
//
//  Created by Stephane Magne
//

import SwiftUI

struct RecipeCard: View {
    let cornerRadius: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            // Top section: Banner (left) + Ingredients (right)
            HStack(spacing: 0) {
                // Left side: Banner + Stats
                VStack(spacing: 0) {
                    // Thin orange banner
                    ZStack(alignment: .leading) {
                        LinearGradient(
                            colors: [.orange, .red],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("FEATURED")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundStyle(.white.opacity(0.8))
                            
                            Text("Spicy Thai Basil")
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                            
                            Text("Chicken Stir-Fry")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.9))
                        }
                        .padding(10)
                    }
                    .frame(height: 72)

                    // Stats below banner
                    VStack(alignment: .leading, spacing: 6) {
                        StatBadge(icon: "clock", value: "25 min")
                        StatBadge(icon: "flame", value: "420 cal")
                        StatBadge(icon: "star.fill", value: "4.8")
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .background(Color(red: 0.96, green: 0.94, blue: 0.90))
                }
                .frame(maxWidth: .infinity)
                
                // Right side: Ingredients
                VStack(alignment: .leading, spacing: 6) {
                    Text("INGREDIENTS")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        IngredientRow(text: "500g chicken thigh")
                        IngredientRow(text: "2 cups Thai basil")
                        IngredientRow(text: "4 cloves garlic")
                        IngredientRow(text: "3 Thai chilies")
                        IngredientRow(text: "2 tbsp oyster sauce")
                        IngredientRow(text: "1 tbsp fish sauce")
                        IngredientRow(text: "1 tsp sugar")
                    }
                    
                    Spacer()
                }
                .padding(10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

                .background(Color(red: 0.96, green: 0.94, blue: 0.90))
            }
            
            // Bottom section: Instructions
            VStack(alignment: .leading, spacing: 6) {
                Text("INSTRUCTIONS")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                
                Text("Heat wok over high heat. Add oil, then garlic and chilies until fragrant. Add chicken and stir-fry until golden, about 5 minutes. Add oyster sauce, fish sauce, and sugar. Toss until coated.")
                    .font(.caption2)
                    .foregroundStyle(.primary.opacity(0.8))
                    .lineLimit(4)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(red: 0.93, green: 0.91, blue: 0.87))
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

private struct StatBadge: View {
    let icon: String
    let value: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(.orange)
            Text(value)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.orange.opacity(0.1))
        .clipShape(Capsule())
    }
}

private struct IngredientRow: View {
    let text: String

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(.orange)
                .frame(width: 5, height: 5)
            Text(text)
                .font(.caption2)
        }
    }
}

#Preview("Recipe Card") {
    RecipeCard(cornerRadius: 16)
        .frame(width: 380, height: 260)
        .padding()
}
