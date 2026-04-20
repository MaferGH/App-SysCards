//
//  Flashcard.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import SwiftUI

// MARK: - MasteryLevel
enum MasteryLevel: String, Codable, CaseIterable {
    case new        = "Nueva"
    case learning   = "Aprendiendo"
    case struggling = "Difícil"
    case mastered   = "Dominada"

    var icon: String {
        switch self {
        case .new:        return ""
        case .learning:   return ""
        case .struggling: return ""
        case .mastered:   return ""
        }
    }

    var color: Color {
        switch self {
        case .new:        return .blue
        case .learning:   return .orange
        case .struggling: return .red
        case .mastered:   return .green
        }
    }
}

// MARK: - Flashcard
struct Flashcard: Identifiable, Codable, Hashable {
    let id: UUID
    var question: String
    var answer: String
    var category: Category
    var createdAt: Date
    var timesStudied: Int
    var timesCorrect: Int

    // Computed: nunca se persiste, siempre se recalcula
    var masteryLevel: MasteryLevel {
        guard timesStudied > 0 else { return .new }
        let ratio = Double(timesCorrect) / Double(timesStudied)
        switch ratio {
        case 0.8...: return .mastered
        case 0.5..<0.8: return .learning
        default: return .struggling
        }
    }

    init(
        id: UUID = UUID(),
        question: String,
        answer: String,
        category: Category,
        createdAt: Date = Date(),
        timesStudied: Int = 0,
        timesCorrect: Int = 0
    ) {
        self.id = id
        self.question = question
        self.answer = answer
        self.category = category
        self.createdAt = createdAt
        self.timesStudied = timesStudied
        self.timesCorrect = timesCorrect
    }
}
