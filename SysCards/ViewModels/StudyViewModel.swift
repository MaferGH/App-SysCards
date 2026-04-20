//
//  StudyViewModel.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class StudyViewModel: ObservableObject {

    // Estado del flujo de estudio
    enum StudyState { case selection, studying, complete }

    @Published private(set) var state: StudyState = .selection
    @Published private(set) var cards: [Flashcard]  = []
    @Published private(set) var currentIndex: Int   = 0
    @Published var isFlipped: Bool = false
    @Published private(set) var correctCount: Int   = 0
    @Published private(set) var incorrectCount: Int = 0

    private var originalCards: [Flashcard] = []

    // MARK: - Computed

    var currentCard: Flashcard? {
        guard currentIndex < cards.count else { return nil }
        return cards[currentIndex]
    }

    var progress: Double {
        guard !cards.isEmpty else { return 0 }
        return Double(currentIndex) / Double(cards.count)
    }

    var accuracy: Double {
        let total = correctCount + incorrectCount
        guard total > 0 else { return 0 }
        return Double(correctCount) / Double(total)
    }

    // MARK: - Intents

    func startSession(with flashcards: [Flashcard]) {
        guard !flashcards.isEmpty else { return }
        originalCards = flashcards
        cards         = flashcards.shuffled()
        currentIndex  = 0
        isFlipped     = false
        correctCount  = 0
        incorrectCount = 0
        withAnimation(.spring) { state = .studying }
    }

    func flip() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            isFlipped.toggle()
        }
    }

    func markCorrect(onRecord: (UUID, Bool) -> Void) {
        guard let card = currentCard else { return }
        correctCount += 1
        onRecord(card.id, true)
        advance()
    }

    func markIncorrect(onRecord: (UUID, Bool) -> Void) {
        guard let card = currentCard else { return }
        incorrectCount += 1
        onRecord(card.id, false)
        advance()
    }

    func restart() {
        cards        = originalCards.shuffled()
        currentIndex = 0
        isFlipped    = false
        correctCount = 0
        incorrectCount = 0
        withAnimation { state = .studying }
    }

    func backToSelection() {
        withAnimation { state = .selection }
    }

    // MARK: - Private

    private func advance() {
        isFlipped = false
        let next = currentIndex + 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            withAnimation(.spring) {
                if next >= self.cards.count {
                    self.state = .complete
                } else {
                    self.currentIndex = next
                }
            }
        }
    }
}
