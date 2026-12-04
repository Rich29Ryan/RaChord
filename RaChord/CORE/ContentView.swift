//
//  ContentView.swift
//  RaChord
//
//  Created by Apprenant 106 on 27/11/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        shareView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Music.self, Artist.self, SongComment.self], inMemory: true)
}
