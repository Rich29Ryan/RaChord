import SwiftUI
import SwiftData
import Foundation

struct commentView: View {
    var manager: ManageSongChoose

    @Environment(\.modelContext) private var modelContext
    @Query private var savedComments: [SongComment]

    @State private var selectedSongId: Int?
    @State private var drafts: [Int: String] = [:]
    @State private var showConfirmation = false
    @State private var showSaveError = false

    var body: some View {
        ScrollView {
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
                                "Écris ton commentaire…",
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
                    .padding(.horizontal)
                    .padding(.vertical, 4)
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button("Enregistrer", action: saveComments)
                .buttonStyle(.borderedProminent)
                .tint(.purpleChord)
                .disabled(manager.songChooseNow.isEmpty)
                .padding()
                .frame(maxWidth: .infinity)
                .background(.background)
        }
        .navigationTitle("Commentaires")
        .navigationDestination(isPresented: $showConfirmation) {
            ContentUnavailableView(
                "Enregistrement terminé",
                systemImage: "checkmark.circle",
                description: Text("Tes commentaires sont disponibles quand tu reviens sur ces morceaux.")
            )
        }
        .alert("Enregistrement impossible", isPresented: $showSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Tes brouillons sont encore là. Tu peux réessayer.")
        }
    }

    private func saveComments() {
        let saveContext = ModelContext(modelContext.container)
        let selectedTrackIds = Set(manager.songChooseNow.map(\.trackId))

        do {
            for (trackId, draft) in drafts where selectedTrackIds.contains(trackId) {
                let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                let descriptor = FetchDescriptor<SongComment>(
                    predicate: #Predicate { $0.trackId == trackId }
                )

                if let comment = try saveContext.fetch(descriptor).first {
                    comment.text = text
                } else if !text.isEmpty {
                    saveContext.insert(SongComment(trackId: trackId, text: text))
                }
            }

            try saveContext.save()
            showConfirmation = true
        } catch {
            showSaveError = true
        }
    }
}

#Preview {
    NavigationStack {
        commentView(manager: ManageSongChoose())
    }
    .modelContainer(for: SongComment.self, inMemory: true)
}
