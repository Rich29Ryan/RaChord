//
//  ContentView.swift
//  RaChord
//
//  Created by Apprenant 106 on 27/11/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(AppSession.self) private var session
    var initialTab: TabBar.Onglet = .bibliotheque

    var body: some View {
        TabBar()
            .onAppear {
                session.selectedTab = initialTab
                session.evaluateDailyShare()
                if session.showsDailyShare {
                    session.markDailyShareAsShown()
                }
            }
    }

   
}

#Preview {
    ContentView()
        .environment(AppSession())
        .environment(RecommendationsViewModel())
        .environmentObject(PreferencesStore())
        .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
}
