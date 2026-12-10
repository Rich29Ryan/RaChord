//
//  SongRowView.swift
//  RaChord
//
//  Created by Apprenant 99 on 08/12/2026.
//
import SwiftUI

struct SongRowView: View {
    let morceau: LibraryViewModel.DisplayedLibraryItem
    var isFavorite: Bool = false

    private var label: String {
        let info = morceau.libraryInfo
        var parts: [String] = []
        if info.hasCategory(.shared) { parts.append("Titre partagé") }
        if info.hasCategory(.received) { parts.append("Titre reçu") }
        return parts.isEmpty ? "Favori" : parts.joined(separator: " · ")
    }

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            AsyncImage(url: morceau.songDetails.artworkUrl100) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Color.gray.opacity(0.2)
            }
            .frame(width: 84, height: 84)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .shadow(color: .black.opacity(0.25), radius: 4, y: 2)

            VStack(alignment: .leading, spacing: 3) {
                Text(morceau.songDetails.trackName)
                    .font(.custom("Outfit-Bold", size: 20))
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Text(morceau.songDetails.artistName)
                    .font(.custom("Outfit-Regular", size: 15))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(label)
                    .font(.custom("Outfit-Regular", size: 13))
                    .foregroundStyle(.yellowChord)
                    .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if isFavorite {
                Image(systemName: "heart.fill")
                    .font(.title3)
                    .foregroundStyle(.yellowChord)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }
}

/*#Preview {
 SongRowView()
 }
 */
