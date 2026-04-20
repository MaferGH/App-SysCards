//
//  HomeView.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var flashcardVM: FlashcardViewModel
    @State private var isShowingAdd = false
    @State private var selectedCategory: Category? = nil

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                Color(.systemGroupedBackground).ignoresSafeArea()

                Group {
                    if flashcardVM.flashcards.isEmpty {
                        emptyStateView
                    } else {
                        mainScrollView
                    }
                }

                // FAB
                Button {
                    isShowingAdd = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 58, height: 58)
                        .background(
                            LinearGradient(
                                colors: [Color.blue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(Circle())
                        .shadow(color: .blue.opacity(0.4), radius: 12, x: 0, y: 6)
                }
                .padding(.trailing, 24)
                .padding(.bottom, 24)
            }
            .navigationTitle("SysCards")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $isShowingAdd) {
                AddFlashcardView()
            }
        }
    }

    // MARK: - Main scroll

    private var mainScrollView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                summaryHeader
                categoryFilter
                cardsList
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 100)
        }
    }

    // MARK: - Summary Header

    private var summaryHeader: some View {
        HStack(spacing: 12) {
            StatCard(
                value: "\(flashcardVM.flashcards.count)",
                label: "Tarjetas",
                icon: "rectangle.stack.fill",
                gradient: [.blue]
            )
            StatCard(
                value: "\(flashcardVM.totalMastered)",
                label: "Dominadas",
                icon: "checkmark.seal.fill",
                gradient: [.green]
            )
            StatCard(
                value: "\(flashcardVM.usedCategories.count)",
                label: "Temas",
                icon: "square.grid.2x2.fill",
                gradient: [.red]
            )
        }
    }

    // MARK: - Category Filter Pills

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                FilterPill(
                    label: "Todas",
                    color: .blue,
                    isSelected: selectedCategory == nil
                ) {
                    withAnimation(.spring(response: 0.3)) { selectedCategory = nil }
                }

                ForEach(flashcardVM.usedCategories) { cat in
                    FilterPill(
                        label: cat.rawValue,
                        color: cat.color,
                        isSelected: selectedCategory == cat
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            selectedCategory = selectedCategory == cat ? nil : cat
                        }
                    }
                }
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 2)
        }
    }

    // MARK: - Cards List

    private var cardsList: some View {
        let categoriesToShow: [Category] = selectedCategory.map { [$0] }
            ?? flashcardVM.usedCategories

        return VStack(spacing: 28) {
            ForEach(categoriesToShow) { category in
                let cards = flashcardVM.flashcards(for: category)
                if !cards.isEmpty {
                    CategorySectionView(
                        category: category,
                        flashcards: cards,
                        onDelete: { offsets in
                            flashcardVM.deleteFlashcard(at: offsets, in: category)
                        }
                    )
                }
            }
        }
    }

    // MARK: - Empty state

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 120, height: 120)
                Image(systemName: "rectangle.stack.badge.plus")
                    .font(.system(size: 48, weight: .light))
                    .foregroundStyle(
                        LinearGradient(colors: [.blue, .indigo], startPoint: .top, endPoint: .bottom)
                    )
            }
            Text("Sin tarjetas aún")
                .font(.system(.title2, design: .rounded, weight: .bold))
            Text("Crea tu primera flashcard\ntocando el botón +")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
    }
}

// MARK: - StatCard

private struct StatCard: View {
    let value: String
    let label: String
    let icon: String
    let gradient: [Color]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(.white)
                .padding(8)
                .background(
                    LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))

            Spacer()

            Text(value)
                .font(.system(.title2, design: .rounded, weight: .bold))
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 100, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - FilterPill

private struct FilterPill: View {
    let label: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(isSelected ? .white : color)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    isSelected
                        ? AnyShapeStyle(color)
                        : AnyShapeStyle(color.opacity(0.12))
                )
                .clipShape(Capsule())
        }
    }
}
