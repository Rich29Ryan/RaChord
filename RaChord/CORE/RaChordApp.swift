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
    @State private var session = AppSession()
    @State private var recommendationsVM = RecommendationsViewModel()
    @State private var preferencesStore = PreferencesStore()
    @State private var recapVM = RecapViewModel()

    var body: some Scene {
        WindowGroup {
            RaChordLaunchView()
                .environment(session)
                .environment(recommendationsVM)
                .environment(preferencesStore)
                .environment(recapVM)
                .modelContainer(
                    for: [Music.self, Artist.self, SongComment.self, LibraryModel.self]
                )
        }
    }
}
