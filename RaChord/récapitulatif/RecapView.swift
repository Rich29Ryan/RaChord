//
//  RecapView.swift
//  RaChord
//
//  Created by Apprenant 99 on 30/11/2026.
//

import SwiftUI
import SwiftData

struct RecapView: View {
    var body: some View {
        LibraryView()
    }
}

#Preview {
    RecapView()
        .modelContainer(for: [LibraryModel.self, Music.self, Artist.self], inMemory: true)
}
