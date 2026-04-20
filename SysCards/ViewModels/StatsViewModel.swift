//
//  StatsViewModel.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class StatsViewModel: ObservableObject {

    @Published private(set) var sessions: [StudySession] = []

    private let persistence = PersistenceService.shared

    init() {
        sessions = persistence.loadSessions()
    }

    // MARK: - Computed

    var totalStudied: Int  { sessions.reduce(0) { $0 + $1.cardsStudied } }
    var totalCorrect: Int  { sessions.reduce(0) { $0 + $1.correctCount } }
    var totalSessions: Int { sessions.count }

    var overallAccuracy: Double {
        guard totalStudied > 0 else { return 0 }
        return Double(totalCorrect) / Double(totalStudied)
    }

    var recentSessions: [StudySession] {
        sessions.sorted { $0.date > $1.date }.prefix(7).map { $0 }
    }

    // (Categoría, precisión) para el gráfico
    var accuracyByCategory: [(name: String, accuracy: Double, color: Color)] {
        Category.allCases.compactMap { cat in
            let catSessions = sessions.filter { $0.categoryName == cat.rawValue }
            guard !catSessions.isEmpty else { return nil }
            let studied = catSessions.reduce(0) { $0 + $1.cardsStudied }
            let correct = catSessions.reduce(0) { $0 + $1.correctCount }
            guard studied > 0 else { return nil }
            return (name: cat.rawValue, accuracy: Double(correct) / Double(studied), color: cat.color)
        }
    }

    // MARK: - Intents

    func addSession(categoryName: String?, cardsStudied: Int, correctCount: Int) {
        let session = StudySession(
            categoryName: categoryName,
            cardsStudied: cardsStudied,
            correctCount: correctCount
        )
        sessions.append(session)
        persistence.saveSessions(sessions)
    }

    func clearStats() {
        sessions.removeAll()
        persistence.saveSessions(sessions)
    }
}
