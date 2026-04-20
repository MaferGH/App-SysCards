//
//  AddFlashcardView.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.

import SwiftUI

struct AddFlashcardView: View {
    @EnvironmentObject private var flashcardVM: FlashcardViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var question: String   = ""
    @State private var answer: String     = ""
    @State private var category: Category = .dataStructures
    @State private var showError: Bool    = false
    @FocusState private var focusedField: Field?

    enum Field { case question, answer }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {

                    // Category picker
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Categoría", systemImage: "square.grid.2x2")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(Category.allCases) { cat in
                                    Button {
                                        withAnimation(.spring(response: 0.3)) { category = cat }
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: cat.icon)
                                                .font(.caption.weight(.semibold))
                                            Text(cat.rawValue)
                                                .font(.caption.weight(.semibold))
                                        }
                                        .foregroundStyle(category == cat ? .white : cat.color)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            category == cat
                                                ? AnyShapeStyle(cat.color)
                                                : AnyShapeStyle(cat.color.opacity(0.1))
                                        )
                                        .clipShape(Capsule())
                                    }
                                }
                            }
                            .padding(.horizontal, 2)
                        }
                    }

                    // Question field
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Pregunta", systemImage: "questionmark.circle.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)

                        TextEditor(text: $question)
                            .focused($focusedField, equals: .question)
                            .frame(minHeight: 90)
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(
                                        focusedField == .question ? category.color.opacity(0.5) : Color(.separator).opacity(0.3),
                                        lineWidth: 1.5
                                    )
                            )
                            .overlay(alignment: .topLeading) {
                                if question.isEmpty {
                                    Text("¿Qué es una cola de prioridad?")
                                        .font(.body)
                                        .foregroundStyle(.tertiary)
                                        .padding(.horizontal, 16)
                                        .padding(.top, 20)
                                        .allowsHitTesting(false)
                                }
                            }
                    }

                    // Answer field
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Respuesta", systemImage: "lightbulb.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)

                        TextEditor(text: $answer)
                            .focused($focusedField, equals: .answer)
                            .frame(minHeight: 120)
                            .padding(12)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(
                                        focusedField == .answer ? category.color.opacity(0.5) : Color(.separator).opacity(0.3),
                                        lineWidth: 1.5
                                    )
                            )
                            .overlay(alignment: .topLeading) {
                                if answer.isEmpty {
                                    Text("Escribe la respuesta aquí...")
                                        .font(.body)
                                        .foregroundStyle(.tertiary)
                                        .padding(.horizontal, 16)
                                        .padding(.top, 20)
                                        .allowsHitTesting(false)
                                }
                            }
                    }

                    if showError {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.circle.fill")
                            Text("Completa la pregunta y la respuesta.")
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.red)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.red.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    // Save button
                    Button(action: save) {
                        Text("Guardar tarjeta")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [category.color, category.color.mix(with: .black, by: 0.15)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(.top, 4)
                }
                .padding(20)
            }
            .navigationTitle("Nueva Tarjeta")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }

    private func save() {
        let q = question.trimmingCharacters(in: .whitespacesAndNewlines)
        let a = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty, !a.isEmpty else { showError = true; return }
        flashcardVM.addFlashcard(question: q, answer: a, category: category)
        dismiss()
    }
}
