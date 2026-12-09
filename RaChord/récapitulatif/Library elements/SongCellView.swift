//
//  SongCellView.swift
//  RaChord
//
//  Created by Apprenant 99 on 08/12/2026.
//

import SwiftUI

struct SongCellView: View {
    let morceau: LibraryViewModel.DisplayedLibraryItem
    var body: some View {
        VStack{
            AsyncImage(url: morceau.songDetails.artworkUrl100 ?? URL(string:""))
            VStack(alignment: .leading){
                Text(morceau.songDetails.trackName)
                    .font(.title2)
                    .font(.custom("outfit-Bold", size: 25))
                Text(morceau.songDetails.artistName)
                    .font(.headline)
                    .font(.custom("outfit-Bold", size: 12))
            }
        }
    }
}

/*#Preview {
    SongCellView(morceau: <#LibraryViewModel.DisplayedLibraryItem#>)
}
*/ 
