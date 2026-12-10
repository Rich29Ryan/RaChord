import SwiftUI
import SwiftData

struct RecapView: View {
    @Environment(RecommendationsViewModel.self) private var RecommendationsVM
    @Environment(RecapViewModel.self) private var vm

    @Query(sort: \LibraryModel.addedDate, order: .reverse) private var storedSongs: [LibraryModel]

    @State private var animateItems = false

    private var sharedSongs: [Music] {
        let startOfDay = Int(Calendar.current.startOfDay(for: .now).timeIntervalSince1970)
        return storedSongs
            .filter { $0.hasCategory(.shared) && $0.addedDate >= startOfDay }
            .reversed()
            .flatMap(\.music)
    }

    // Les titres supprimés ne sont plus affichés
    private var likedCards: [RecapViewModel.CardItem] {
        vm.cards.filter { !$0.isRejected }
    }

    var body: some View {
        ZStack {
            Image(.raBackground)
                .resizable()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 35) {

                    // MARK: Tu as aimé
                    VStack(alignment: .leading, spacing: 25) {
                        sectionTitle("Tu as aimé...", delay: 0.1)

                        if likedCards.isEmpty {
                            emptyText("Aucun titre aimé aujourd'hui")
                        } else {
                            ForEach(Array(likedCards.enumerated()), id: \.element.id) { index, card in
                                RecapSongRow(
                                    imageURL: card.song.artworkUrl100,
                                    title: card.song.trackName,
                                    album: card.song.collectionName ?? "",
                                    artist: card.song.artistName,
                                    
                                    imageOnLeft: index % 2 == 0,
                                    visible: animateItems,
                                    delay: 0.2 + Double(index) * 0.15
                                )
                            }
                        }
                    }

                    // MARK: Tu as recommandé
                    VStack(alignment: .leading, spacing: 25) {
                        sectionTitle("Tu as recommandé...", delay: 0.1)

                        if sharedSongs.isEmpty {
                            emptyText("Aucun titre partagé aujourd'hui")
                        } else {
                            ForEach(Array(sharedSongs.enumerated()), id: \.element.id) { index, song in
                                RecapSongRow(
                                    imageURL: URL(string: song.image),
                                    title: song.titre,
                                    album: song.album,
                                    artist: song.artist.first?.nameArist ?? "Artiste inconnu",
                                    imageOnLeft: index % 2 == 0,
                                    visible: animateItems,
                                    delay: 0.2 + Double(index) * 0.15
                                )
                            }
                        }
                    }

                }
                .padding(.top, 30)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            vm.prepareRecap(from: RecommendationsVM)
            UserDefaults.standard.set(Date(), forKey: "lastRecapDate")
            withAnimation {
                animateItems = true
            }
        }
    }

    private func sectionTitle(_ text: String, delay: Double) -> some View {
        Text(text)
            .font(.custom("Outfit-Bold", size: 32))
            .foregroundStyle(.white)
            .padding(.horizontal)
            .opacity(animateItems ? 1 : 0)
            .offset(y: animateItems ? 0 : 20)
            .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(delay), value: animateItems)
    }

    private func emptyText(_ text: String) -> some View {
        Text(text)
            .font(.custom("Outfit-Regular", size: 16))
            .foregroundStyle(.white.opacity(0.7))
            .padding(.horizontal, 24)
    }
}

// MARK: - Ligne : pochette d'un côté, titre/artiste du côté opposé
private struct RecapSongRow: View {
    let imageURL: URL?
    let title: String
    let album : String
    let artist: String
    let imageOnLeft: Bool
    let visible: Bool
    let delay: Double

    private var cover: some View {
        AsyncImage(url: imageURL) { image in
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
        } placeholder: {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.1))
        }
        .frame(width: 140, height: 140)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var info: some View {
        VStack(alignment: imageOnLeft ? .leading : .trailing, spacing: 4) {
            Text(title)
                .font(.custom("Outfit-Bold", size: 20))
                .foregroundStyle(.white)
                .lineLimit(2)

            if !album.isEmpty {
                Text(album)
                    .font(.custom("Outfit-Bold", size: 15))
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(2)
            }

            Text(artist)
                .font(.custom("Outfit-Regular", size: 15))
                .foregroundStyle(.white.opacity(0.7))
                .lineLimit(2)
        }
        .multilineTextAlignment(imageOnLeft ? .leading : .trailing)
        .frame(maxWidth: .infinity, alignment: imageOnLeft ? .leading : .trailing)
    }
    

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            if imageOnLeft {
                cover
                info
            } else {
                info
                cover
            }
        }
        .padding(.horizontal, 24)
        .opacity(visible ? 1 : 0)
        .offset(y: visible ? 0 : 30)
        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(delay), value: visible)
    }
}

#Preview {
    NavigationStack {
        RecapView()
    }
    .modelContainer(
        for: [LibraryModel.self, Music.self, Artist.self, SongComment.self],
        inMemory: true
    )
    .environment(AppSession())
    .environment(RecommendationsViewModel())
    .environment(RecapViewModel())
}
