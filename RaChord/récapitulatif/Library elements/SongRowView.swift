//
//  SongRowView.swift
//  RaChord
//
//  Created by Apprenant 99 on 08/12/2026.
//

import SwiftUI

struct SongRowView: View {
    let morceau: LibraryViewModel.DisplayedLibraryItem
    var body: some View {
        HStack{
            AsyncImage(url: morceau.songDetails.artworkUrl100) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Color.gray.opacity(0.2)
            }
            .frame(width: 100, height: 100)
            .clipped()

            VStack{
                Text(morceau.songDetails.trackName)
                    .font(.title2)
                    .font(.custom("outfit-Bold", size: 30))
                Text(morceau.songDetails.artistName)
                    .font(.headline)
                    .font(.custom("outfit-Bold", size: 15))
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/*#Preview {
 SongRowView()
 }
 */
