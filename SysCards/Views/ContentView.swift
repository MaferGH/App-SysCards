//
//  ContentView.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Inicio", systemImage: "rectangle.stack.fill")
                }

            StudyModeView()
                .tabItem {
                    Label("Estudiar", systemImage: "brain.head.profile")
                }

            QuizView()
                .tabItem {
                    Label("Quiz", systemImage: "checkmark.seal.fill")
                }

            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(FlashcardViewModel())
        .environmentObject(StatsViewModel())
}
