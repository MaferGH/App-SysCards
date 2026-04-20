//
//  QuizViewModel.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class QuizViewModel: ObservableObject {

    enum QuizState { case selection, quizzing, complete }

    @Published private(set) var state: QuizState      = .selection
    @Published private(set) var questions: [QuizQuestion] = []
    @Published private(set) var currentIndex: Int     = 0
    @Published private(set) var selectedIndex: Int?   = nil
    @Published private(set) var isAnswered: Bool      = false
    @Published private(set) var score: Int            = 0
    @Published private(set) var results: [QuizResult] = []

    // MARK: - Computed

    var currentQuestion: QuizQuestion? {
        guard currentIndex < questions.count else { return nil }
        return questions[currentIndex]
    }

    var progress: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(currentIndex) / Double(questions.count)
    }

    var accuracy: Double {
        guard !results.isEmpty else { return 0 }
        return Double(score) / Double(results.count)
    }

    // MARK: - Intents

    func startQuiz(from flashcards: [Flashcard]) {
        guard flashcards.count >= 2 else { return }
        let selected  = Array(flashcards.shuffled().prefix(min(10, flashcards.count)))
        questions     = selected.map { makeQuestion(for: $0, pool: flashcards) }
        currentIndex  = 0
        selectedIndex = nil
        isAnswered    = false
        score         = 0
        results       = []
        withAnimation { state = .quizzing }
    }

    func selectAnswer(_ index: Int) {
        guard !isAnswered, let question = currentQuestion else { return }
        selectedIndex = index
        isAnswered    = true
        let correct   = index == question.correctIndex
        if correct { score += 1 }
        results.append(QuizResult(question: question, selectedIndex: index, isCorrect: correct))
    }

    func nextQuestion() {
        let next = currentIndex + 1
        withAnimation(.spring) {
            if next >= questions.count {
                state = .complete
            } else {
                currentIndex  = next
                selectedIndex = nil
                isAnswered    = false
            }
        }
    }

    func restart(from flashcards: [Flashcard]) {
        startQuiz(from: flashcards)
    }

    func backToSelection() {
        withAnimation { state = .selection }
    }

    // MARK: - Private

    private func makeQuestion(for card: Flashcard, pool: [Flashcard]) -> QuizQuestion {
        // Toma 3 respuestas incorrectas del pool
        let wrongAnswers = pool
            .filter { $0.id != card.id }
            .shuffled()
            .prefix(3)
            .map { $0.answer }

        var options = [card.answer] + wrongAnswers
        // Si hay menos de 4 cards en el pool, rellenamos con respuestas genéricas
        while options.count < 4 {
            options.append("Opción \(options.count + 1)")
        }
        options.shuffle()
        let correctIndex = options.firstIndex(of: card.answer) ?? 0
        return QuizQuestion(flashcard: card, options: options, correctIndex: correctIndex)
    }
}
