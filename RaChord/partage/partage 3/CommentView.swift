
import SwiftUI
import SwiftData

struct CommentView: View {
    var manager: ManageSongChoose
    let onFinish: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Query private var savedComments: [SongComment]

    @State private var selectedSongId: Int?
    @State private var drafts: [Int: String] = [:]
    @State private var showSaveError = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Partage tes commentaires pour chacun des titres.")
                    .foregroundStyle(.secondary)

                LazyVStack(spacing: 12) {
                    ForEach(manager.songChooseNow) { song in
                        songCommentRow(for: song)
                    }
                }
            }
            .padding(.horizontal)
        }
        .safeAreaInset(edge: .bottom) {
            saveButton
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Commentaires")
                    .font(.custom("Outfit-Bold", size: 40))
                    .foregroundStyle(.redChord)
            }
        }
        .alert("Enregistrement impossible", isPresented: $showSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Tes brouillons sont encore là. Tu peux réessayer.")
        }
        .onAppear(perform: preloadDrafts)
    }

    private func songCommentRow(for song: ITunesSong) -> some View {
        VStack(spacing: 8) {
            Button {
                withAnimation(.snappy) {
                    selectedSongId = selectedSongId == song.trackId
                        ? nil
                        : song.trackId
                }
            } label: {
                songCardView(
                    coverSong: song.artworkUrl100?.absoluteString ?? "",
                    songName: song.trackName,
                    songArtist: song.artistName,
                    album: song.collectionName ?? "",
                    songId: song.trackId,
                    songPreview: song.previewUrl,
                    manager: manager,
                    allowsSelection: false
                )
            }
            .buttonStyle(.plain)
            .accessibilityHint("Ouvre ou ferme le champ de commentaire")

            if selectedSongId == song.trackId {
                TextField(
                    "Partage ton commentaire…",
                    text: Binding(
                        get: { drafts[song.trackId, default: ""] },
                        set: { drafts[song.trackId] = $0 }
                    ),
                    axis: .vertical
                )
                .lineLimit(3...6)
                .padding(15)
                .background(
                    .gray.opacity(0.1),
                    in: RoundedRectangle(cornerRadius: 15)
                )
            }
        }
        .padding(.vertical, 4)
    }

    private var saveButton: some View {
        Button("Enregistrer", action: saveComments)
            .buttonStyle(.borderedProminent)
            .tint(.purpleChord)
            .disabled(manager.songChooseNow.isEmpty)
            .padding()
            .frame(maxWidth: .infinity)
            .background(.background)
    }

    private func preloadDrafts() {
        let commentsByTrackId = Dictionary(
            savedComments.map { ($0.trackId, $0.text) },
            uniquingKeysWith: { _, latest in latest }
        )

        for song in manager.songChooseNow
        where drafts[song.trackId] == nil {
            drafts[song.trackId] = commentsByTrackId[song.trackId] ?? ""
        }
    }

    private func saveComments() {
        let selectedTrackIds = Set(
            manager.songChooseNow.map(\.trackId)
        )

        let existingByTrackId = Dictionary(
            savedComments.map { ($0.trackId, $0) },
            uniquingKeysWith: { _, latest in latest }
        )

        do {
            for (trackId, draft) in drafts
            where selectedTrackIds.contains(trackId) {
                let text = draft.trimmingCharacters(
                    in: .whitespacesAndNewlines
                )

                if let existing = existingByTrackId[trackId] {
                    if text.isEmpty {
                        modelContext.delete(existing)
                    } else {
                        existing.text = text
                    }
                } else if !text.isEmpty {
                    modelContext.insert(
                        SongComment(trackId: trackId, text: text)
                    )
                }
            }

            try modelContext.save()
            try manager.saveShare(in: modelContext)
            onFinish()

        } catch {
            print("Erreur sauvegarde commentaires :", error)
            showSaveError = true
        }
    }
}


#Preview {
    let previewManager = ManageSongChoose()
    previewManager.songChooseNow = [
        ITunesSong(
            trackId: 101,
            trackName: "Midnight City",
            artistName: "M83",
            collectionName: "Hurry Up, We're Dreaming",
            artworkUrl100: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music124/v4/3b/8f/2c/3b8f2c7e-5e7c-1a2b-9c3d-4e5f6a7b8c9d/source/100x100bb.jpg"),
            previewUrl: nil
        ),
        ITunesSong(
            trackId: 102,
            trackName: "Blinding Lights",
            artistName: "The Weeknd",
            collectionName: "After Hours",
            artworkUrl100: nil,
            previewUrl: nil
        ),
        ITunesSong(
            trackId: 103,
            trackName: "Get Lucky",
            artistName: "Daft Punk",
            collectionName: "Random Access Memories",
            artworkUrl100: nil,
            previewUrl: nil
        )
    ]

    return
        NavigationStack{
            CommentView(
            manager: previewManager,
            onFinish: {
                print("Commentaires enregistrés (preview)")
            }
            )
        }
    .modelContainer(
        for: [SongComment.self, LibraryModel.self, Music.self, Artist.self],
        inMemory: true
    )
    .environment(AppSession())
    .environment(RecommendationsViewModel())
}
