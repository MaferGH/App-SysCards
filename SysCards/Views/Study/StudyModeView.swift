//
//  StudyModeView.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import SwiftUI

struct StudyModeView: View {
    @EnvironmentObject private var flashcardVM: FlashcardViewModel
    @EnvironmentObject private var statsVM: StatsViewModel
    @StateObject private var studyVM = StudyViewModel()

    var body: some View {
        NavigationStack {
            Group {
                switch studyVM.state {
                case .selection: selectionView
                case .studying:  studyingView
                case .complete:  completionView
                }
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Estudiar")
            .navigationBarTitleDisplayMode(studyVM.state == .selection ? .large : .inline)
        }
    }

    // MARK: - Selection

    private var selectionView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {

                // Hero card — todas
                StudyDeckCard(
                    title: "Todas las tarjetas",
                    subtitle: "\(flashcardVM.flashcards.count) tarjetas · mezcla completa",
                    icon: "rectangle.stack.fill",
                    gradient: [.blue],
                    cardCount: flashcardVM.flashcards.count
                ) {
                    studyVM.startSession(with: flashcardVM.flashcards)
                }

                Divider().padding(.vertical, 4)

                Text("Por categoría")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(flashcardVM.usedCategories) { category in
                    let cards = flashcardVM.flashcards(for: category)
                    StudyDeckCard(
                        title: category.rawValue,
                        subtitle: "\(cards.count) tarjetas",
                        icon: category.icon,
                        gradient: [category.color, category.color.mix(with: .black, by: 0.2)],
                        cardCount: cards.count
                    ) {
                        studyVM.startSession(with: cards)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 40)
        }
    }

    // MARK: - Studying

    private var studyingView: some View {
        VStack(spacing: 0) {

            // ── Progress bar + counter ──
            VStack(spacing: 8) {
                HStack {
                    Text("\(studyVM.currentIndex + 1) / \(studyVM.cards.count)")
                        .font(.system(.caption, design: .rounded, weight: .bold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    HStack(spacing: 14) {
                        Label("\(studyVM.correctCount)", systemImage: "checkmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.green)
                        Label("\(studyVM.incorrectCount)", systemImage: "xmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.red)
                    }
                }
                .padding(.horizontal, 24)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color(.systemFill))
                            .frame(height: 4)
                        Capsule()
                            .fill(LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * studyVM.progress, height: 4)
                            .animation(.spring(response: 0.4), value: studyVM.progress)
                    }
                }
                .frame(height: 4)
                .padding(.horizontal, 24)
            }
            .padding(.top, 16)
            .padding(.bottom, 20)

            Spacer()

            // ── Flip Card ──
            if let card = studyVM.currentCard {
                FlipCardView(card: card, isFlipped: studyVM.isFlipped)
                    .padding(.horizontal, 20)
                    .onTapGesture { studyVM.flip() }

                Text(studyVM.isFlipped ? "Toca para ver la pregunta" : "Toca para revelar la respuesta")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding(.top, 14)
                    .animation(.easeInOut, value: studyVM.isFlipped)
            }

            Spacer()

            // ── Action buttons ──
            VStack(spacing: 12) {
                if studyVM.isFlipped {
                    HStack(spacing: 12) {
                        ActionButton(
                            label: "No lo sé",
                            icon: "xmark",
                            color: .red
                        ) {
                            studyVM.markIncorrect { id, correct in
                                flashcardVM.recordStudy(cardId: id, correct: correct)
                            }
                        }

                        ActionButton(
                            label: "¡Lo sé!",
                            icon: "checkmark",
                            color: .green
                        ) {
                            studyVM.markCorrect { id, correct in
                                flashcardVM.recordStudy(cardId: id, correct: correct)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                Button("Terminar sesión") {
                    saveSessionAndReturn()
                }
                .font(.caption)
                .foregroundStyle(.tertiary)
                .padding(.bottom, 4)
            }
            .animation(.spring(response: 0.35), value: studyVM.isFlipped)
            .padding(.bottom, 24)
        }
    }

    // MARK: - Completion

    private var completionView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                Spacer().frame(height: 20)

                // Trophy
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: studyVM.accuracy >= 0.8
                                    ? [.yellow.opacity(0.2), .orange.opacity(0.1)]
                                    : [.blue.opacity(0.15), .indigo.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 130, height: 130)

                    Image(systemName: studyVM.accuracy >= 0.8 ? "trophy.fill" : "checkmark.circle.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(
                            LinearGradient(
                                colors: studyVM.accuracy >= 0.8 ? [.yellow, .orange] : [.blue, .indigo],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }

                VStack(spacing: 6) {
                    Text(studyVM.accuracy >= 0.8 ? "¡Excelente!" : "¡Sesión lista!")
                        .font(.system(.title, design: .rounded, weight: .bold))
                    Text("\(Int(studyVM.accuracy * 100))% de precisión")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // Stats row
                HStack(spacing: 12) {
                    ResultTile(value: "\(studyVM.correctCount)", label: "Correctas", color: .green)
                    ResultTile(value: "\(studyVM.incorrectCount)", label: "Incorrectas", color: .red)
                    ResultTile(value: "\(studyVM.cards.count)", label: "Total", color: .blue)
                }
                .padding(.horizontal, 20)

                // Buttons
                VStack(spacing: 10) {
                    Button {
                        studyVM.restart()
                    } label: {
                        Label("Repetir sesión", systemImage: "arrow.clockwise")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    Button {
                        saveSessionAndReturn()
                    } label: {
                        Text("Volver")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(Color(.secondarySystemGroupedBackground))
                            .foregroundStyle(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 40)
        }
    }

    private func saveSessionAndReturn() {
        if studyVM.correctCount + studyVM.incorrectCount > 0 {
            statsVM.addSession(
                categoryName: nil,
                cardsStudied: studyVM.correctCount + studyVM.incorrectCount,
                correctCount: studyVM.correctCount
            )
        }
        studyVM.backToSelection()
    }
}

// MARK: - StudyDeckCard

private struct StudyDeckCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let gradient: [Color]
    let cardCount: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 52, height: 52)
                    Image(systemName: icon)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(.body, design: .rounded, weight: .semibold))
                        .foregroundStyle(.primary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.tertiary)
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .disabled(cardCount == 0)
        .opacity(cardCount == 0 ? 0.4 : 1)
    }
}

// MARK: - ActionButton

private struct ActionButton: View {
    let label: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.body.weight(.bold))
                Text(label)
                    .font(.body.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(color.opacity(0.12))
            .foregroundStyle(color)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(color.opacity(0.25), lineWidth: 1)
            )
        }
    }
}

// MARK: - ResultTile

private struct ResultTile: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .foregroundStyle(color)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - FlipCardView

private struct FlipCardView: View {
    let card: Flashcard
    let isFlipped: Bool

    var body: some View {
        ZStack {
            CardFaceView(
                text: card.question,
                label: "PREGUNTA",
                icon: "questionmark.circle.fill",
                isFront: true,
                category: card.category
            )
            .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
            .opacity(isFlipped ? 0 : 1)

            CardFaceView(
                text: card.answer,
                label: "RESPUESTA",
                icon: "lightbulb.fill",
                isFront: false,
                category: card.category
            )
            .rotation3DEffect(.degrees(isFlipped ? 0 : -180), axis: (x: 0, y: 1, z: 0))
            .opacity(isFlipped ? 1 : 0)
        }
        .animation(.spring(response: 0.55, dampingFraction: 0.78), value: isFlipped)
        .frame(height: 270)
    }
}

private struct CardFaceView: View {
    let text: String
    let label: String
    let icon: String
    let isFront: Bool
    let category: Category

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Label(label, systemImage: icon)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(isFront ? .secondary : category.color)
                Spacer()
            }
            .padding(.horizontal, 22)
            .padding(.top, 22)

            Spacer()

            Text(text)
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(.primary)
                .lineSpacing(5)
                .padding(.horizontal, 22)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            isFront
                ? Color(.secondarySystemGroupedBackground)
                : category.color.opacity(0.07)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    isFront
                        ? Color(.separator).opacity(0.5)
                        : category.color.opacity(0.3),
                    lineWidth: 1
                )
        )
        .shadow(color: .black.opacity(0.07), radius: 12, x: 0, y: 6)
    }
}
