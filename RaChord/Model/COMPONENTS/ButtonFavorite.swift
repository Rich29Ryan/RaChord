//
//  ButtonFavorite.swift
//  RaChord
//
//  Created by apprenant05 on 01/12/2026.
//

import SwiftUI
import SwiftData

struct ButtonFavorite: View {
    var music: Music
    var isFavorite: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .foregroundStyle(.yellowChord)
                .font(.title)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    @Previewable @State var isFavorite = false

    let sampleMusic = Music(
        titre: "GOD'S PLAN",
        artist: [Artist(nameArist: "Drake", photoArtist: "")],
        album: "Scorpion",
        genre: [.rap],
        mood: [],
        moment: [],
        energie: [],
        image: ""
    )

    ButtonFavorite(
        music: sampleMusic,
        isFavorite: isFavorite,
        action: {
            isFavorite.toggle()
        }
    )
    .modelContainer(for: [LibraryModel.self], inMemory: true)
}
