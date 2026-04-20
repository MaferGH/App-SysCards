//
//  QuizView.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.

import SwiftUI

struct QuizView: View {
    @EnvironmentObject private var flashcardVM: FlashcardViewModel
    @EnvironmentObject private var statsVM: StatsViewModel
    @StateObject private var quizVM = QuizViewModel()

    var body: some View {
        NavigationStack {
            Group {
                switch quizVM.state {
                case .selection: selectionView
                case .quizzing:  quizzingView
                case .complete:  completionView
                }
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Quiz")
            .navigationBarTitleDisplayMode(quizVM.state == .selection ? .large : .inline)
        }
    }

    // MARK: - Selection

    private var selectionView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                QuizDeckCard(
                    title: "Quiz General",
                    subtitle: "Hasta 10 preguntas de todas las categorías",
                    icon: "rectangle.stack.fill",
                    gradient: [.blue],
                    count: flashcardVM.flashcards.count
                ) { quizVM.startQuiz(from: flashcardVM.flashcards) }

                Divider().padding(.vertical, 4)

                Text("Por categoría")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(flashcardVM.usedCategories) { category in
                    let cards = flashcardVM.flashcards(for: category)
                    QuizDeckCard(
                        title: category.rawValue,
                        subtitle: "\(min(10, cards.count)) preguntas",
                        icon: category.icon,
                        gradient: [category.color, category.color.mix(with: .black, by: 0.2)],
                        count: cards.count
                    ) { quizVM.startQuiz(from: cards) }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 40)
        }
    }

    // MARK: - Quizzing

    private var quizzingView: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                HStack {
                    Text("Pregunta \(quizVM.currentIndex + 1) de \(quizVM.questions.count)")
                        .font(.caption.weight(.bold)).foregroundStyle(.secondary)
                    Spacer()
                    Text("\(quizVM.score) pts")
                        .font(.caption.weight(.bold)).foregroundStyle(.blue)
                }
                .padding(.horizontal, 24)

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color(.systemFill)).frame(height: 4)
                        Capsule()
                            .fill(LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * quizVM.progress, height: 4)
                            .animation(.spring(response: 0.4), value: quizVM.progress)
                    }
                }
                .frame(height: 4)
                .padding(.horizontal, 24)
            }
            .padding(.vertical, 16)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    if let question = quizVM.currentQuestion {
                        VStack(alignment: .leading, spacing: 10) {
                            Label(question.flashcard.category.rawValue, systemImage: question.flashcard.category.icon)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(question.flashcard.category.color)
                            Text(question.flashcard.question)
                                .font(.system(.title3, design: .rounded, weight: .semibold))
                                .lineSpacing(3)
                        }
                        .padding(18)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .overlay(RoundedRectangle(cornerRadius: 18).stroke(question.flashcard.category.color.opacity(0.25), lineWidth: 1))

                        ForEach(question.options.indices, id: \.self) { index in
                            optionButton(text: question.options[index], index: index, question: question)
                        }

                        if quizVM.isAnswered {
                            Button { quizVM.nextQuestion() } label: {
                                Text(quizVM.currentIndex + 1 == quizVM.questions.count ? "Ver resultados" : "Siguiente →")
                                    .font(.body.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 15)
                                    .background(LinearGradient(colors: [.blue], startPoint: .leading, endPoint: .trailing))
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
                .animation(.spring(response: 0.35), value: quizVM.isAnswered)
            }
        }
    }

    private func optionButton(text: String, index: Int, question: QuizQuestion) -> some View {
        let isSelected = quizVM.selectedIndex == index
        let isCorrect  = index == question.correctIndex
        let letters    = ["A","B","C","D"]

        let bg: Color = {
            guard quizVM.isAnswered else { return isSelected ? .blue.opacity(0.08) : Color(.secondarySystemGroupedBackground) }
            if isCorrect { return .green.opacity(0.1) }
            if isSelected { return .red.opacity(0.1) }
            return Color(.secondarySystemGroupedBackground)
        }()
        let border: Color = {
            guard quizVM.isAnswered else { return isSelected ? .blue : Color(.separator).opacity(0.5) }
            if isCorrect { return .green }
            if isSelected { return .red }
            return Color(.separator).opacity(0.3)
        }()
        let fg: Color = {
            guard quizVM.isAnswered else { return .primary }
            if isCorrect { return .green }
            if isSelected { return .red }
            return .secondary
        }()

        return Button { quizVM.selectAnswer(index) } label: {
            HStack(spacing: 12) {
                Text(index < letters.count ? letters[index] : "\(index+1)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(border)
                    .frame(width: 26, height: 26)
                    .background(border.opacity(0.12))
                    .clipShape(Circle())

                Text(text)
                    .font(.subheadline).foregroundStyle(fg)
                    .multilineTextAlignment(.leading).lineSpacing(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if quizVM.isAnswered {
                    if isCorrect { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green) }
                    else if isSelected { Image(systemName: "xmark.circle.fill").foregroundStyle(.red) }
                }
            }
            .padding(14)
            .background(bg)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(border, lineWidth: 1.5))
        }
        .disabled(quizVM.isAnswered)
        .animation(.spring(response: 0.3), value: quizVM.isAnswered)
    }

    // MARK: - Completion

    private var completionView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 28) {
                Spacer().frame(height: 20)

                ZStack {
                    Circle().stroke(Color(.systemFill), lineWidth: 14).frame(width: 130, height: 130)
                    Circle()
                        .trim(from: 0, to: quizVM.accuracy)
                        .stroke(
                            LinearGradient(colors: [scoreColor, scoreColor.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: 14, lineCap: .round)
                        )
                        .frame(width: 130, height: 130)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 1.0), value: quizVM.accuracy)
                    VStack(spacing: 2) {
                        Text("\(Int(quizVM.accuracy * 100))%")
                            .font(.system(.title2, design: .rounded, weight: .bold)).foregroundStyle(scoreColor)
                        Text("precisión").font(.caption2).foregroundStyle(.secondary)
                    }
                }

                VStack(spacing: 4) {
                    Text(scoreTitle).font(.system(.title2, design: .rounded, weight: .bold))
                    Text("\(quizVM.score) de \(quizVM.results.count) correctas").font(.subheadline).foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Detalle").font(.headline)
                    ForEach(quizVM.results) { result in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: result.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundStyle(result.isCorrect ? .green : .red).font(.title3)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(result.question.flashcard.question).font(.caption.weight(.semibold)).lineLimit(2)
                                if !result.isCorrect {
                                    Text("✓ \(result.question.options[result.question.correctIndex])")
                                        .font(.caption).foregroundStyle(.secondary).lineLimit(2)
                                }
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.horizontal, 20)

                VStack(spacing: 10) {
                    Button { quizVM.restart(from: flashcardVM.flashcards) } label: {
                        Label("Nuevo quiz", systemImage: "arrow.clockwise")
                            .font(.body.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 15)
                            .background(LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing))
                            .foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    Button { saveQuizSession(); quizVM.backToSelection() } label: {
                        Text("Volver").font(.body.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 15)
                            .background(Color(.secondarySystemGroupedBackground)).foregroundStyle(.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(.horizontal, 20).padding(.bottom, 40)
            }
        }
        .onAppear { saveQuizSession() }
    }

    private var scoreColor: Color {
        switch quizVM.accuracy {
        case 0.9...: return .yellow
        case 0.7..<0.9: return .green
        case 0.5..<0.7: return .blue
        default: return .orange
        }
    }
    private var scoreTitle: String {
        switch quizVM.accuracy {
        case 0.9...: return "¡Sobresaliente! 🏆"
        case 0.7..<0.9: return "¡Muy bien! ⭐️"
        case 0.5..<0.7: return "¡Buen intento!"
        default: return "Sigue practicando"
        }
    }
    private func saveQuizSession() {
        guard !quizVM.results.isEmpty else { return }
        statsVM.addSession(categoryName: nil, cardsStudied: quizVM.results.count, correctCount: quizVM.score)
    }
}

// MARK: - QuizDeckCard
private struct QuizDeckCard: View {
    let title: String; let subtitle: String; let icon: String
    let gradient: [Color]; let count: Int; let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 52, height: 52)
                    Image(systemName: icon).font(.title3.weight(.semibold)).foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(.body, design: .rounded, weight: .semibold)).foregroundStyle(.primary)
                    Text(subtitle).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .disabled(count < 2).opacity(count < 2 ? 0.4 : 1)
    }
}
