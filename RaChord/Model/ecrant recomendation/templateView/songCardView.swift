//
//  songCardView.swift
//  RaChord
//
//  Created by Apprenant 106 on 30/11/2026.
//

import SwiftUI

struct songCardView: View {
var coverSong: String
    var songName: String
    var songArtist: String
    var album: String
    var isSelect: Bool
var body: some View {
        ZStack {
            Rectangle()
               
                .cornerRadius(30)
                .foregroundStyle(.white)
                .shadow(radius: 10)
            HStack {
        Image(coverSong)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                VStack(alignment: .leading){
                    Text(songName)
                        .font(.title2)
                        .fontWeight(.bold)
                    Text(songArtist)
                    Text(album)
                }
                
                Button {
                    if isSelect == true {
                        isSelect == false
                    }
                    else {
                        isSelect == true
                    }
                } label: {
                    Image(systemName: "plus.app.fill")
                        .font(.system(size: 70))
                        .foregroundStyle(.gray)
                }
                    
                Spacer()
            }
            .padding()
        }
        .frame(width: 350, height: 150)

    }
}

#Preview {
    songCardView(coverSong: "TestImageCover", songName: "Megatron", songArtist: "LayLow", album: "Trinity", isSelect: false)
}
