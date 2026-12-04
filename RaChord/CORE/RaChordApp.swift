//
//  RaChordApp.swift
//  RaChord
//
//  Created by Apprenant 106 on 27/11/2026.
//

import SwiftUI
import SwiftData

@main
struct RaChordApp: App {
//    @State private var recommendationsVM = RecommendationsViewModel()
    
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [Library.self, Music.self, Artist.self, SongComment.self])
    }
}
// creer une rootview abandonner cette page
