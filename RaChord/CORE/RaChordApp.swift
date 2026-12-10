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

    var body: some Scene {
        WindowGroup {
            RaChordLaunchView()
                .environment(AppSession())
                .environment(RecommendationsViewModel())
                .environment(PreferencesStore())
                .environment(RecapViewModel())
                .modelContainer(
                    for: [
                        Music.self,
                        Artist.self,
                        SongComment.self,
                        LibraryModel.self
                    ]
                )
        }
    }
}
