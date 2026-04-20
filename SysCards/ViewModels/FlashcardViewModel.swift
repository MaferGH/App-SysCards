//
//  FlashcardViewModel.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import Foundation
import Combine
import SwiftUI


@MainActor
final class FlashcardViewModel: ObservableObject {

    @Published private(set) var flashcards: [Flashcard] = []

    private let persistence = PersistenceService.shared

    // MARK: - Computed
    var usedCategories: [Category] {
        let ids = Set(flashcards.map { $0.category.id })
        return Category.allCases.filter { ids.contains($0.id) }
    }

    var totalMastered: Int {
        flashcards.filter { $0.masteryLevel == .mastered }.count
    }

    func flashcards(for category: Category) -> [Flashcard] {
        flashcards.filter { $0.category == category }
    }

    // MARK: - Init
    init() {
        if let saved = persistence.loadFlashcards() {
            flashcards = saved
        } else {
            flashcards = Self.sampleData
            persistence.saveFlashcards(flashcards)
        }
    }

    // MARK: - Intents (CRUD)

    func addFlashcard(question: String, answer: String, category: Category) {
        let q = question.trimmingCharacters(in: .whitespacesAndNewlines)
        let a = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty, !a.isEmpty else { return }

        flashcards.append(Flashcard(question: q, answer: a, category: category))
        save()
    }

    func updateFlashcard(_ updated: Flashcard) {
        guard let i = flashcards.firstIndex(where: { $0.id == updated.id }) else { return }
        flashcards[i] = updated
        save()
    }

    func deleteFlashcard(at offsets: IndexSet, in category: Category) {
        let cards  = flashcards(for: category)
        let idsToDelete = offsets.map { cards[$0].id }
        flashcards.removeAll { idsToDelete.contains($0.id) }
        save()
    }

    func deleteAllFlashcards(in category: Category) {
        flashcards.removeAll { $0.category == category }
        save()
    }

    /// Elimina una tarjeta por su ID (usado desde FlashcardDetailView)
    func deleteAllFlashcards(matching id: UUID) {
        flashcards.removeAll { $0.id == id }
        save()
    }

    // Llamado desde Study/Quiz al registrar respuesta
    func recordStudy(cardId: UUID, correct: Bool) {
        guard let i = flashcards.firstIndex(where: { $0.id == cardId }) else { return }
        flashcards[i].timesStudied += 1
        if correct { flashcards[i].timesCorrect += 1 }
        save()
    }

    private func save() {
        persistence.saveFlashcards(flashcards)
    }

    // MARK: - Sample Data (primera vez que abre la app)
    static let sampleData: [Flashcard] = [
        Flashcard(question: "¿Qué es una pila (stack)?",
                  answer: "Estructura LIFO: el último en entrar es el primero en salir. Operaciones: push, pop, peek.",
                  category: .dataStructures),
        Flashcard(question: "¿Qué es una cola (queue)?",
                  answer: "Estructura FIFO: el primero en entrar es el primero en salir. Operaciones: enqueue, dequeue.",
                  category: .dataStructures),
        Flashcard(question: "¿Qué es un árbol binario de búsqueda?",
                  answer: "Árbol donde los hijos izquierdos son menores y los derechos mayores al padre. Búsqueda O(log n) promedio.",
                  category: .dataStructures),
        Flashcard(question: "¿Qué es una tabla hash?",
                  answer: "Estructura que mapea claves a valores con una función hash. Acceso O(1) promedio.",
                  category: .dataStructures),
        Flashcard(question: "¿Qué es una lista enlazada?",
                  answer: "Colección de nodos donde cada uno tiene un dato y un puntero al siguiente. Inserción O(1), búsqueda O(n).",
                  category: .dataStructures),
        Flashcard(question: "¿Qué significa TCP?",
                  answer: "Transmission Control Protocol. Orientado a conexión, garantiza entrega ordenada y sin errores mediante ACKs.",
                  category: .networks),
        Flashcard(question: "¿Qué es una dirección IP?",
                  answer: "Identificador único por dispositivo en red. IPv4: 32 bits (ej. 192.168.1.1). IPv6: 128 bits.",
                  category: .networks),
        Flashcard(question: "¿Qué es DNS?",
                  answer: "Domain Name System. Traduce nombres de dominio (google.com) a direcciones IP numéricas.",
                  category: .networks),
        Flashcard(question: "¿Qué es HTTP vs HTTPS?",
                  answer: "HTTP transfiere datos sin cifrado. HTTPS añade TLS/SSL para cifrar la comunicación extremo a extremo.",
                  category: .networks),
        Flashcard(question: "¿Qué es una subred?",
                  answer: "División lógica de una red IP. Se define con una máscara de subred (ej. 255.255.255.0 = /24).",
                  category: .networks),
        Flashcard(question: "¿Qué es una llave primaria?",
                  answer: "Columna o conjunto de columnas que identifica de forma única cada fila en una tabla. No puede ser nula ni duplicada.",
                  category: .databases),
        Flashcard(question: "¿Qué es normalización en BD?",
                  answer: "Proceso de organizar tablas para reducir redundancia y dependencias. Formas normales: 1FN, 2FN, 3FN, FNBC.",
                  category: .databases),
        Flashcard(question: "¿Qué es un JOIN en SQL?",
                  answer: "Combina filas de dos tablas basándose en columnas relacionadas. Tipos: INNER, LEFT, RIGHT, FULL OUTER.",
                  category: .databases),
        Flashcard(question: "¿Qué es un índice en BD?",
                  answer: "Estructura que acelera las consultas a costa de espacio. Similar al índice de un libro. Mejora SELECT, ralentiza INSERT/UPDATE.",
                  category: .databases),
        Flashcard(question: "¿Qué es un deadlock?",
                  answer: "Dos o más procesos bloqueados mutuamente, cada uno esperando un recurso que el otro tiene. Ninguno puede continuar.",
                  category: .operatingSystems),
        Flashcard(question: "¿Qué es un proceso vs un hilo?",
                  answer: "Proceso: programa en ejecución con su propio espacio de memoria. Hilo: unidad dentro de un proceso, comparte memoria.",
                  category: .operatingSystems),
        Flashcard(question: "¿Qué es la memoria virtual?",
                  answer: "Técnica que usa espacio en disco como extensión de RAM. Permite ejecutar programas más grandes que la memoria física disponible.",
                  category: .operatingSystems),
        Flashcard(question: "¿Qué es el planificador de CPU?",
                  answer: "Componente del SO que decide qué proceso usa la CPU y cuándo. Algoritmos: FIFO, Round Robin, SJF, Prioridad.",
                  category: .operatingSystems),
        Flashcard(question: "¿Qué es una API REST?",
                  answer: "Interfaz usando HTTP con verbos GET, POST, PUT, DELETE. Stateless: cada request contiene toda la información necesaria.",
                  category: .programming),
        Flashcard(question: "¿Qué es Big O Notation?",
                  answer: "Notación para describir la complejidad de un algoritmo. O(1) constante, O(log n) logarítmica, O(n) lineal, O(n²) cuadrática.",
                  category: .programming),
        Flashcard(question: "¿Qué es Git?",
                  answer: "Sistema de control de versiones distribuido. Permite rastrear cambios, crear ramas y colaborar. Comandos clave: commit, push, pull, merge.",
                  category: .programming),
        Flashcard(question: "¿Qué es recursión?",
                  answer: "Función que se llama a sí misma. Necesita un caso base para terminar. Útil para problemas como árboles, factorial, Fibonacci.",
                  category: .programming),
    ]
}
