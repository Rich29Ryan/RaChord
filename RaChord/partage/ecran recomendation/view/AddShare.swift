//
//  AddShare.swift
//  RaChord
//
//  Created by Apprenant 106 on 30/11/2026.
//




import SwiftUI
import SwiftData

struct AddShare: View {
    @State private var viewModel = AddShareViewModel()
    @State private var manager = ManageSongChoose()
    @State private var searchText = ""

    private var canShare: Bool {
        manager.songChooseNow.count >= 3
    }

    var body: some View {
        VStack(spacing: 12) {
            searchBar

            ScrollView {
                LazyVStack(spacing: 8) {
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
                    }
                }
                .padding(.horizontal)

                if !manager.songChooseNow.isEmpty {
                    selectedSongsBar
                }
            }
        }
        .navigationTitle("Choisis tes recos")
        .safeAreaInset(edge: .bottom) {
            if canShare {
                shareButton
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.snappy, value: canShare)
        .task(id: searchText) {
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else {
                viewModel.itunesSongs = []
                return
            }
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            await viewModel.searchITunes(query)
        }
    }

    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.title3)
                .foregroundStyle(.purpleChord)

            TextField(
                "",
                text: $searchText,
                prompt: Text("Recherche un son").foregroundStyle(.purpleChord)
            )
            .font(.title3)
            .tint(.purple)
            .autocorrectionDisabled()
        }
        .padding()
        .background(.gray.opacity(0.15), in: RoundedRectangle(cornerRadius: 15))
        .padding(.horizontal)
    }

    private var selectedSongsBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(manager.songChooseNow) { chosenSong in
                    Text(chosenSong.trackName)
                        .font(.caption.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.purpleChord.opacity(0.15), in: .capsule)
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
    }

    private var shareButton: some View {
        NavigationLink {
            CommentView(manager: manager)
        } label: {
            Text("PARTAGER (\(manager.songChooseNow.count)/3)")
                .foregroundStyle(.white)
                .bold()
                .padding(.vertical, 16)
                .padding(.horizontal, 32)
                .background(.purpleChord, in: .capsule)
        }
        .padding(.bottom, 8)
    }
}

#Preview {
    NavigationStack {
        AddShare()
    }
    .environment(AppSession())
    .environment(RecommendationsViewModel())
    .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
}
