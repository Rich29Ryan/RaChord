
import SwiftUI
import SwiftData

struct AddShare: View {
    @Environment(\.modelContext) private var modelContext
    
    let onFinish: () -> Void
    var manager: ManageSongChoose

    @State private var viewModel = AddShareViewModel()
    @State private var searchText = ""

    @Query(sort: \Music.titre)
    private var music: [Music]

    @Query(sort: \Artist.nameArist)
    private var artist: [Artist]

    var filteredMusic: [Music] {
        music.filter {
            $0.titre.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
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
                .clipShape(
                    RoundedRectangle(cornerRadius: 15)
                )
                .padding(.horizontal)

                ScrollView {
                    LazyVStack {
                        ForEach(viewModel.itunesSongs) { song in
                            songCardView(
                                coverSong: song.artworkUrl100?.absoluteString ?? "",
                                songName: song.trackName,
                                songArtist: song.artistName,
                                album: song.collectionName ?? "",
                                songId: song.trackId,
                                songPreview: song.previewUrl,
                                manager: manager
                            )
                            .padding(.horizontal)
                            .padding(.vertical, 4)
                        }

                        HStack {
                            ForEach(manager.songChooseNow) { chosenSong in
                                Text(chosenSong.trackName)
                            }
                        }
                    }
                }

                Button {
                    saveSharedMusics()
                    onFinish()
                } label: {
                    HStack{
                        Text("PARTAGER")
                            
                        Text("\(manager.songChooseNow.count)/3")
                                   .font(.caption)
                    }
                    .foregroundStyle(.white)
                    .bold()
                    .padding(20)
                    .background(
                        .purpleChord,
                        in: RoundedRectangle(cornerRadius: 30)
                    )
                }
                .disabled(manager.songChooseNow.count < 3)
                .opacity(manager.songChooseNow.count >= 3 ? 1.0 : 0.0)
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


//MARK: Fonctions

private func saveSharedMusics() {
    for song in manager.songChooseNow {

        let music = song.toMusic()

        let entry = LibraryModel(
            trackId: song.trackId,
            addedDate: Int(Date().timeIntervalSince1970),
            category: [.shared],
            music: [music]
        )

        modelContext.insert(entry)
    }

    do {
        try modelContext.save()
        print("Les 3 morceaux partagés ont été enregistrés.")
    } catch {
        print("Erreur SwiftData : \(error)")
    }
}


} // fin Struct


//MARK: Preview
#Preview {
    NavigationStack {
        AddShare(
            onFinish: {},
            manager: ManageSongChoose()
        )
    }
        .modelContainer(
            for: [Music.self, Artist.self, SongComment.self],
            inMemory: true
        )
}
