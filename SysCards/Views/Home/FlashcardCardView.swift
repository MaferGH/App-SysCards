//
//  FlashcardCardView.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import SwiftUI

struct FlashcardCardView: View {
    let flashcard: Flashcard

    private var category: Category { flashcard.category }
    private var mastery: MasteryLevel { flashcard.masteryLevel }

    var body: some View {
        HStack(spacing: 0) {

            // Barra lateral
            RoundedRectangle(cornerRadius: 3)
                .fill(category.color)
                .frame(width: 3)
                .padding(.vertical, 12)
                .padding(.leading, 14)

            VStack(alignment: .leading, spacing: 6) {
                // Mastery badge
                HStack {
                    Spacer()
                    Label(mastery.rawValue, systemImage: mastery.icon)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(mastery.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(mastery.color.opacity(0.1))
                        .clipShape(Capsule())
                }

                Text(flashcard.question)
                    .font(.system(.callout, design: .rounded, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Text(flashcard.answer)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: category.color.opacity(0.08), radius: 6, x: 0, y: 3)
    }
}
