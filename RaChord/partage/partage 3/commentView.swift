import SwiftUI
import SwiftData
import Foundation

struct commentView: View {
    var manager: ManageSongChoose
    let onFinish: () -> Void

    @Environment(\.modelContext) private var modelContext
    
    @Query private var savedComments: [SongComment]

    @State private var selectedSongId: Int?
    @State private var drafts: [Int: String] = [:]
    @State private var showSaveError = false
    @State private var navigateToEnvie = false
    
    
    var body: some View {
        ScrollView {
            VStack {
                Text("Partage tes commentaires pour chacun des titres.")
                    .foregroundStyle(.secondary)
                    .padding(.bottom)

                LazyVStack(spacing: 12) {
                    ForEach(manager.songChooseNow) { song in
                        VStack(spacing: 8) {
                            Button {
                                withAnimation(.easeInOut) {
                                    selectedSongId = selectedSongId == song.trackId ? nil : song.trackId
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
                                        get: {
                                            drafts[song.trackId]
                                            ?? savedComments.first { $0.trackId == song.trackId }?.text
                                            ?? ""
                                        },
                                        set: { drafts[song.trackId] = $0 }
                                    ),
                                    axis: .vertical
                                )
                                .lineLimit(3...6)
                                .padding(15)
                                .background(.gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 15))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .padding(.horizontal)
        }
        
        .safeAreaInset(edge: .bottom) {
            Button("Enregistrer") {
                saveComments()
            }
            .buttonStyle(.borderedProminent)
            .tint(.purpleChord)
            .disabled(manager.songChooseNow.isEmpty)
            .padding()
            .frame(maxWidth: .infinity)
            .background(.background)
        }
       
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Commentaires")
                    .font(.custom("Outfit-Bold", size: 40))
                    .foregroundStyle(Color(.redChord))
            }
        }
        .navigationDestination(isPresented: $navigateToEnvie) {
            NavigationStack {
                EnviesView()
                    .environment(RecommendationsViewModel())
            }
        }
        .alert("Enregistrement impossible", isPresented: $showSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Tes brouillons sont encore là. Tu peux réessayer.")
        }
    }

    private func saveComments() {
        let selectedTrackIds = Set(manager.songChooseNow.map(\.trackId))

        do {
            for (trackId, draft) in drafts where selectedTrackIds.contains(trackId) {
                let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)

                if let existing = savedComments.first(where: { $0.trackId == trackId }) {
                    if text.isEmpty {
                        modelContext.delete(existing)
                    } else {
                        existing.text = text
                    }
                } else if !text.isEmpty {
                    modelContext.insert(SongComment(trackId: trackId, text: text))
                }
            }

            try modelContext.save()
            navigateToEnvie = true        } catch {
            showSaveError = true
        }
    }
}

#Preview {
    let previewManager = ManageSongChoose()
    let sampleSongs = [
        ITunesSong(trackId: 101, trackName: "Midnight City", artistName: "M83", collectionName: "Hurry Up, We're Dreaming", artworkUrl100: nil, previewUrl: nil),
        ITunesSong(trackId: 102, trackName: "Blinding Lights", artistName: "The Weeknd", collectionName: "After Hours", artworkUrl100: nil, previewUrl: nil),
        ITunesSong(trackId: 103, trackName: "Get Lucky", artistName: "Daft Punk", collectionName: "Random Access Memories", artworkUrl100: nil, previewUrl: nil)
    ]

    previewManager.songChooseNow = sampleSongs

    return NavigationStack {
        commentView(manager: previewManager, onFinish: {
            print("Commentaires enregistrés (preview)")
        })
    }
    .modelContainer(for: [SongComment.self, LibraryModel.self], inMemory: true)
    .environment(RecommendationsViewModel())
}
