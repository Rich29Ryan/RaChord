//
//  AddShare.swift
//  RaChord
//
//  Created by Apprenant 106 on 30/11/2026.
//




import SwiftUI
import SwiftData

struct AddShare: View {
    let onFinish: () -> Void
    var manager: ManageSongChoose

    @State private var viewModel = AddShareViewModel()
    @State private var searchText = ""
    @State private var searchRetry = 0

    private var canShare: Bool {
        manager.songChooseNow.count >= 3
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
                        if viewModel.isLoading {
                            ProgressView("Recherche en cours…")
                        } else if viewModel.searchError != nil {
                            Text("La recherche iTunes a échoué.")
                                .foregroundStyle(.secondary)
                            Button("Réessayer") {
                                searchRetry += 1
                            }
                        }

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
                .disabled(!canShare)
                .opacity(canShare ? 1.0 : 0.0)
            }
        }
        .task(id: [searchText, String(searchRetry)]) {
            await viewModel.searchITunes(searchText)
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
    .environment(AppSession())
    .environment(RecommendationsViewModel())
    .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
}
