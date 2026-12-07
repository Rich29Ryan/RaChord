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
            RootView()
        }
        .modelContainer(for: [LibraryModel.self, Music.self, Artist.self, SongComment.self])
    }
}
