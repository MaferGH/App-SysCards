//
//  CategorySectionView.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import SwiftUI

struct CategorySectionView: View {
    let category: Category
    let flashcards: [Flashcard]
    let onDelete: (IndexSet) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // ── Header ──
            HStack(spacing: 10) {
                Image(systemName: category.icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(7)
                    .background(category.color)
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                Text(category.rawValue)
                    .font(.system(.subheadline, design: .rounded, weight: .bold))

                Spacer()

                Text("\(flashcards.count) tarjetas")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(category.color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(category.color.opacity(0.12))
                    .clipShape(Capsule())
            }

            // ── Cards ──
            VStack(spacing: 8) {
                ForEach(Array(flashcards.enumerated()), id: \.element.id) { index, card in
                    NavigationLink(destination: FlashcardDetailView(flashcard: card)) {
                        FlashcardCardView(flashcard: card)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            onDelete(IndexSet(integer: index))
                        } label: {
                            Label("Eliminar", systemImage: "trash")
                        }
                    }
                    .contextMenu {
                        Button(role: .destructive) {
                            onDelete(IndexSet(integer: index))
                        } label: {
                            Label("Eliminar tarjeta", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }
}
