//
//  StatsView.swift
//  SysCards
//
//
//  Created by Fernanda García on 05/04/26.

import SwiftUI

struct StatsView: View {
    @EnvironmentObject private var statsVM: StatsViewModel
    @EnvironmentObject private var flashcardVM: FlashcardViewModel
    @State private var showClearConfirm = false

    var body: some View {
        NavigationStack {
            Group {
                if statsVM.sessions.isEmpty {
                    emptyStateView
                } else {
                    mainScrollView
                }
            }
            .navigationTitle("Estadísticas")
            .navigationBarTitleDisplayMode(.large)
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .toolbar {
                if !statsVM.sessions.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showClearConfirm = true } label: {
                            Image(systemName: "trash").foregroundStyle(.red)
                        }
                    }
                }
            }
            .confirmationDialog("¿Borrar todas las estadísticas?", isPresented: $showClearConfirm, titleVisibility: .visible) {
                Button("Borrar todo", role: .destructive) { statsVM.clearStats() }
                Button("Cancelar", role: .cancel) {}
            } message: { Text("No se puede deshacer.") }
        }
    }

    private var mainScrollView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                summaryHeader
                if !statsVM.accuracyByCategory.isEmpty { categorySection }
                recentSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 40)
        }
    }

    // MARK: Summary

    private var summaryHeader: some View {
        HStack(spacing: 12) {
            BigStatCard(value: "\(statsVM.totalSessions)", label: "Sesiones", icon: "brain.head.profile", gradient: [.purple])
            BigStatCard(value: "\(statsVM.totalStudied)", label: "Estudiadas", icon: "rectangle.stack.fill", gradient: [.blue])
            BigStatCard(value: "\(Int(statsVM.overallAccuracy * 100))%", label: "Precisión", icon: "target", gradient: [.green])
        }
    }

    // MARK: Category accuracy

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Precisión por categoría")
                .font(.system(.headline, design: .rounded, weight: .bold))

            VStack(spacing: 10) {
                ForEach(statsVM.accuracyByCategory, id: \.name) { item in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(item.name).font(.subheadline.weight(.semibold))
                            Spacer()
                            Text("\(Int(item.accuracy * 100))%")
                                .font(.subheadline.weight(.bold)).foregroundStyle(item.color)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(item.color.opacity(0.12)).frame(height: 7)
                                Capsule()
                                    .fill(LinearGradient(colors: [item.color, item.color.opacity(0.7)], startPoint: .leading, endPoint: .trailing))
                                    .frame(width: geo.size.width * item.accuracy, height: 7)
                                    .animation(.spring(response: 0.8), value: item.accuracy)
                            }
                        }
                        .frame(height: 7)
                    }
                    .padding(14)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }

    // MARK: Recent sessions

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Sesiones recientes")
                .font(.system(.headline, design: .rounded, weight: .bold))

            VStack(spacing: 8) {
                ForEach(statsVM.recentSessions) { session in
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(accuracyColor(session.accuracy).opacity(0.12))
                                .frame(width: 44, height: 44)
                            Text("\(Int(session.accuracy * 100))%")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(accuracyColor(session.accuracy))
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(session.categoryName ?? "General")
                                .font(.subheadline.weight(.semibold))
                            Text(session.date.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(session.correctCount)/\(session.cardsStudied)")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.primary)
                    }
                    .padding(12)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }

    private func accuracyColor(_ acc: Double) -> Color {
        acc >= 0.7 ? .green : acc >= 0.4 ? .orange : .red
    }

    // MARK: Empty

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle().fill(Color.blue.opacity(0.1)).frame(width: 120, height: 120)
                Image(systemName: "chart.bar.xaxis")
                    .font(.system(size: 48, weight: .light))
                    .foregroundStyle(LinearGradient(colors: [.blue], startPoint: .top, endPoint: .bottom))
            }
            Text("Sin datos aún")
                .font(.system(.title2, design: .rounded, weight: .bold))
            Text("Completa sesiones de estudio\no quiz para ver tu progreso.")
                .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.white)
    }
}

private struct BigStatCard: View {
    let value: String; let label: String; let icon: String; let gradient: [Color]
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.body.weight(.semibold)).foregroundStyle(.white)
                .padding(8)
                .background(LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            Spacer()
            Text(value).font(.system(.title2, design: .rounded, weight: .bold))
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .padding(14).frame(maxWidth: .infinity, minHeight: 100, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
