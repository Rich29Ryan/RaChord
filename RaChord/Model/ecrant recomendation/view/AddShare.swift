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
    @State private var viewModel = AddShareViewModel()
    @Query(sort: \Music.titre)
    private var music: [Music]
    @State private var manager = ManageSongChoose()
    
    @Query(sort: \Artist.nameArist)
    private var artist: [Artist]
    @State private var searchText = ""
    var filteredMusic: [Music] {
        music.filter {
            $0.titre.localizedCaseInsensitiveContains(searchText)
        }
    }
    private let itunesService = ITunesService()
    
    
    var body: some View {
        NavigationStack {
        ZStack {
            VStack {
                HStack {
                    Text("Choisis tes recos")
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(.redChord)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 5)
                
                HStack(spacing: 12) {

                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 24))
                            .foregroundStyle(.purpleChord)

                        TextField(
                            "",
                            text: $searchText,
                            prompt: Text("Recherche un son")
                                .foregroundColor(.purpleChord)
                        )
                        .font(.system(size: 22))
                        .tint(.purple)

                    }

                .padding()
                .background(.gray.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .padding(.horizontal)
                
                ScrollView {
                    VStack {
                        
                        
                        ForEach(viewModel.itunesSongs) { song in
                            
                            songCardView(
                                coverSong: song.artworkUrl100?.absoluteString ?? "",
                                songName: song.trackName,
                                songArtist: song.artistName,
                                album: song.collectionName ?? "",
                                songId: song.trackId,
                                songPreview: song.previewUrl ?? URL(string: "https://example.com")!,
                                isSelect: false,
                                manager: manager
                            )
                            .padding(.horizontal)
                            .padding(.vertical, 4)
                            
                        }
                        
                        HStack {
                            ForEach(manager.songChooseNow) {
                                choosenSong in
                                Text(choosenSong.trackName)
                                
                            }
                        }
                    }
                }
                
                NavigationLink {
                    commentView(songChoosen: $manager.songChooseNow)
                } label: {

                    Text("PARTAGER")
                        .foregroundStyle(.white)
                        .bold()
                        .padding(20)
                        .background(.purpleChord, in: RoundedRectangle(cornerRadius: 30))
                        .opacity(manager.songChooseNow.count >= 3 ? 1.0 : 0.0)
                }
            }
            }
        }
        .task(id: searchText) {
            await viewModel.searchITunes(searchText)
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
