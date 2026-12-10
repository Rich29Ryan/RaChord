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
                print(">>> CONTENTVIEW APPARAÎT <<<")
                print(">>> ONGLET AVANT :", session.selectedTab)

//                session.selectedTab = initialTab
                session.evaluateDailyShare()

                print(">>> ONGLET APRÈS :", session.selectedTab)

                if session.showsDailyShare {
                    session.markDailyShareAsShown()
                }
            }
            .onDisappear {
                print("CONTENTVIEW disparaît")
            }
    }

   
}

#Preview {
    ContentView()
        .environment(AppSession())
        .environment(RecommendationsViewModel())
        .environment(PreferencesStore())
        .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
}
