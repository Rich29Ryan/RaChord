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
            AsyncImage(url: morceau.songDetails.artworkUrl100 ?? URL(string:""))
            VStack{
                Text(morceau.songDetails.trackName)
                    .font(.title2)
                    .font(.custom("outfit-Bold", size: 30))
                Text(morceau.songDetails.artistName)
                    .font(.headline)
                    .font(.custom("outfit-Bold", size: 15))
            }
        }
    }
}

/*#Preview {
 SongRowView()
 }
 */
