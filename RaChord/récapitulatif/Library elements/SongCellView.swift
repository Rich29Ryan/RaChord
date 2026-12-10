//
//  SongCellView.swift
//  RaChord
//
//  Created by Apprenant 99 on 08/12/2026.
//
import SwiftUI

struct SongCellView: View {
    let morceau: LibraryViewModel.DisplayedLibraryItem
    var isFavorite: Bool = false

    var body: some View {
        VStack(spacing: 8) {
            AsyncImage(url: morceau.songDetails.artworkUrl100) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Color.gray.opacity(0.2)
            }
            .frame(height: 130)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(alignment: .topTrailing) {
                if isFavorite {
                    Image(systemName: "heart.fill")
                        .font(.subheadline)
                        .foregroundStyle(.yellowChord)
                        .padding(8)
                }
            }

            VStack(spacing: 2) {
                Text(morceau.songDetails.trackName)
                    .font(.custom("Outfit-Bold", size: 16))
                    .lineLimit(2)
                Text(morceau.songDetails.artistName)
                    .font(.custom("Outfit-Regular", size: 13))
                    .lineLimit(1)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white.opacity(0.28))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.white.opacity(0.5), lineWidth: 1)
                )
        )
    }
}

/*#Preview {
    SongCellView(morceau: <#LibraryViewModel.DisplayedLibraryItem#>)
}
*/ 
