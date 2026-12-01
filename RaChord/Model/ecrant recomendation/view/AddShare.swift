//
//  AddShare.swift
//  RaChord
//
//  Created by Apprenant 106 on 30/11/2026.
//
import SwiftUI
import SwiftData

struct AddShare: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Music.titre)
    private var music: [Music]
    
    @Query(sort: \Artist.nameArist)
    private var artist: [Artist]
    @State private var searchText = ""
    var filteredMusic: [Music] {
        music.filter {
            $0.titre.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    
    var body: some View {
        VStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.gray)
                
                TextField("Rechercher une musique...", text: $searchText)
                    .autocorrectionDisabled()
            }
            .padding()
            .background(.gray.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .padding(.horizontal)
            
            ScrollView {
                VStack {
                    Button {
                        loadMusics()
                    } label: {
                        Text("add music")
                    }
                    
                    ForEach(searchText == "" ? music : filteredMusic) { music in
                        songCardView(
                            coverSong: music.image,
                            songName: music.titre,
                            songArtist: music.artist
                                .map { $0.nameArist }
                                .joined(separator: ", "),
                            album: music.album,
                            isSelect: false
                        ).padding()
                    }
                }
            }
        }
    }
    func loadMusics() {
        let musics = makeBaseMusics()

        print("Musiques à ajouter : \(musics.count)")

        for song in musics {
            modelContext.insert(song)
        }

        do {
            try modelContext.save()
            print("Sauvegarde réussie !")
            print("Nombre de musiques : \(music.count)")
        } catch {
            print("Erreur SwiftData : \(error)")
        }
    }
    
}
    
    

#Preview {
    AddShare()
        .modelContainer(
            for: [Music.self, Artist.self],
            inMemory: true
        )
}
