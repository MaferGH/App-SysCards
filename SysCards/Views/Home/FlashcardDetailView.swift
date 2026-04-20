//
//  FlashcardDetailView.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.

import SwiftUI

struct FlashcardDetailView: View {
    let flashcard: Flashcard
    @EnvironmentObject private var flashcardVM: FlashcardViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirm = false

    private var category: Category { flashcard.category }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {

                // Category badge
                Label(category.rawValue, systemImage: category.icon)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(category.color)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(category.color.opacity(0.12))
                    .clipShape(Capsule())

                // Question block
                infoBlock(label: "PREGUNTA", icon: "questionmark.circle.fill",
                          content: flashcard.question,
                          bg: Color(.secondarySystemGroupedBackground), border: nil)

                // Answer block
                infoBlock(label: "RESPUESTA", icon: "lightbulb.fill",
                          content: flashcard.answer,
                          bg: category.color.opacity(0.07), border: category.color.opacity(0.25))

                // Stats
                HStack(spacing: 10) {
                    statPill(value: "\(flashcard.timesStudied)", label: "Vistas", color: .blue)
                    statPill(value: "\(flashcard.timesCorrect)", label: "Correctas", color: .green)
                    statPill(value: flashcard.masteryLevel.rawValue, label: "Nivel", color: flashcard.masteryLevel.color)
                }

                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                    Text("Creada el \(flashcard.createdAt.formatted(date: .abbreviated, time: .omitted))")
                }
                .font(.caption).foregroundStyle(.tertiary)

                // Delete
                Button(role: .destructive) { showDeleteConfirm = true } label: {
                    Label("Eliminar tarjeta", systemImage: "trash")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity).padding(.vertical, 15)
                        .background(Color.red.opacity(0.09))
                        .foregroundStyle(.red)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.red.opacity(0.2), lineWidth: 1))
                }
                .padding(.top, 4)
            }
            .padding(20)
        }
        .navigationTitle("Detalle")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .confirmationDialog("¿Eliminar esta tarjeta?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Eliminar", role: .destructive) {
                flashcardVM.deleteAllFlashcards(matching: flashcard.id)
                dismiss()
            }
            Button("Cancelar", role: .cancel) {}
        } message: { Text("Esta acción no se puede deshacer.") }
    }

    private func infoBlock(label: String, icon: String, content: String, bg: Color, border: Color?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(label, systemImage: icon)
                .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            Text(content).font(.body).foregroundStyle(.primary).lineSpacing(4)
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(bg).clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay {
            if let border { RoundedRectangle(cornerRadius: 16).stroke(border, lineWidth: 1) }
        }
    }

    private func statPill(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value).font(.subheadline.weight(.bold)).foregroundStyle(color)
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
        .background(color.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
