//
//  StudyModels.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import Foundation

// MARK: - StudySession (para estadísticas)
struct StudySession: Identifiable, Codable {
    let id: UUID
    let date: Date
    let categoryName: String?   // String en lugar de Category para Codable seguro
    let cardsStudied: Int
    let correctCount: Int

    var accuracy: Double {
        guard cardsStudied > 0 else { return 0 }
        return Double(correctCount) / Double(cardsStudied)
    }

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        categoryName: String? = nil,
        cardsStudied: Int,
        correctCount: Int
    ) {
        self.id = id
        self.date = date
        self.categoryName = categoryName
        self.cardsStudied = cardsStudied
        self.correctCount = correctCount
    }
}

// MARK: - QuizQuestion
struct QuizQuestion: Identifiable {
    let id = UUID()
    let flashcard: Flashcard
    let options: [String]       // 4 opciones de respuesta
    let correctIndex: Int
}

// MARK: - QuizResult
struct QuizResult: Identifiable {
    let id = UUID()
    let question: QuizQuestion
    let selectedIndex: Int
    let isCorrect: Bool
}
