//
//  SysCardsApp.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import SwiftUI

@main
struct SysCardsApp: App {
    // Los ViewModels principales viven aquí para ser compartidos
    // en toda la app vía @EnvironmentObject
    @StateObject private var flashcardVM = FlashcardViewModel()
    @StateObject private var statsVM     = StatsViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(flashcardVM)
                .environmentObject(statsVM)
        }
    }
}
