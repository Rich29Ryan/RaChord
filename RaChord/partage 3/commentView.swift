
import SwiftUI

struct commentView: View {

    @Binding var songChoosen: [ITunesSong]

    @State private var manager = ManageSongChoose()

    var body: some View {

        ScrollView {
            LazyVStack {
                ForEach(songChoosen) { song in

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

                }
            }
        }
    }
}

#Preview {
    commentView(songChoosen: .constant([
        ITunesSong(
            trackId: 1,
            trackName: "SICKO MODE",
            artistName: "Travis Scott",
            collectionName: "ASTROWORLD",
            artworkUrl100: nil,
            previewUrl: nil
        ),

        ITunesSong(
            trackId: 2,
            trackName: "FE!N",
            artistName: "Travis Scott",
            collectionName: "UTOPIA",
            artworkUrl100: nil,
            previewUrl: nil
        ),

        ITunesSong(
            trackId: 3,
            trackName: "Heartless",
            artistName: "Kanye West",
            collectionName: "808s & Heartbreak",
            artworkUrl100: nil,
            previewUrl: nil
        )
    ]))
}
