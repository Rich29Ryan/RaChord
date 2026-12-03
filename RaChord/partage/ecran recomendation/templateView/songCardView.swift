
import SwiftUI

struct songCardView: View {

    var coverSong: String
    var songName: String
    var songArtist: String
    var album: String
    var songId: Int
    var songPreview: URL

    @State var isSelect: Bool

    var manager: ManageSongChoose

    var body: some View {

        HStack(spacing: 12) {

            // COVER

            Group {

                if let url = URL(string: coverSong),
                   ["http", "https"].contains(url.scheme?.lowercased() ?? "") {

                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ProgressView()
                    }

                } else {

                    Image(coverSong)
                        .resizable()
                        .scaledToFill()

                }

            }
            .frame(width: 100, height: 100)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 10))

            // INFORMATIONS

            VStack(alignment: .leading, spacing: 5) {

                Text(songName)
                    .font(.title3)
                    .fontWeight(.bold)
                    .lineLimit(1)

                Text(songArtist)
                    .font(.subheadline)
                    .lineLimit(1)

                Text(album)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // BOUTON

            Button {

                isSelect.toggle()

                if isSelect == true {

                    if let coverURL = URL(string: coverSong) {

                        manager.AddSongToHistory(
                            songName: songName,
                            songCoverUrl: coverURL,
                            songArtist: songArtist,
                            songAlbum: album,
                            songId: songId,
                            songPreview: songPreview
                        )

                    } else {
                        isSelect = false
                    }

                } else {

                    manager.DeletesSongToHistory(songId: songId)

                }

            } label: {

                Image(systemName: "plus.app.fill")
                    .font(.system(size: 45))
                    .foregroundStyle(isSelect ? .yellowChord : .gray)

            }
            .buttonStyle(.plain)

        }
        .padding(15)
        .frame(maxWidth: .infinity)
        .frame(height: 140)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 30))
        .shadow(color: .black.opacity(0.15), radius: 5)

    }
}

#Preview {

    songCardView(
        coverSong: "https://example.com/cover.jpg",
        songName: "Heartless",
        songArtist: "Kanye West",
        album: "808s & Heartbreak",
        songId: 123456,
        songPreview: URL(string: "https://example.com/preview.m4a")!,
        isSelect: false,
        manager: ManageSongChoose()
    )
    .padding()

}
