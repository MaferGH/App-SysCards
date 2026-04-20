//
//  PersistenceService.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import Foundation

// Persiste datos usando UserDefaults con JSON encoding.
// Fácil de migrar a CoreData en el futuro.

final class PersistenceService {
    static let shared = PersistenceService()
    private init() {}

    private enum Keys {
        static let flashcards = "syscards_flashcards_v2"
        static let sessions   = "syscards_sessions_v1"
    }

    // MARK: - Flashcards
    func saveFlashcards(_ cards: [Flashcard]) {
        guard let data = try? JSONEncoder().encode(cards) else { return }
        UserDefaults.standard.set(data, forKey: Keys.flashcards)
    }

    func loadFlashcards() -> [Flashcard]? {
        guard
            let data = UserDefaults.standard.data(forKey: Keys.flashcards),
            let cards = try? JSONDecoder().decode([Flashcard].self, from: data)
        else { return nil }
        return cards
    }

    // MARK: - Sessions
    func saveSessions(_ sessions: [StudySession]) {
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        UserDefaults.standard.set(data, forKey: Keys.sessions)
    }

    func loadSessions() -> [StudySession] {
        guard
            let data = UserDefaults.standard.data(forKey: Keys.sessions),
            let sessions = try? JSONDecoder().decode([StudySession].self, from: data)
        else { return [] }
        return sessions
    }
}
