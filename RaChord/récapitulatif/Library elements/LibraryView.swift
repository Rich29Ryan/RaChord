//
//  LibraryView.swift
//  RaChord
//
//  Created by Apprenant 99 on 30/11/2026.
//
import SwiftUI
import SwiftData

struct LibraryView: View {
    @Query(sort: \LibraryModel.addedDate, order: .reverse) private var libraries: [LibraryModel]
    private let vm = LibraryViewModel()
    
    @State private var isGridView = false
    @State private var selectedFilter = 1
    
    private let columns = [
        GridItem(.flexible(), spacing: 12, alignment: .top),
        GridItem(.flexible(), spacing: 12, alignment: .top)
    ]
    
    private let filters: [(tag: Int, title: String)] = [
        (1, "Tout"), (2, "Reçus"), (3, "Partagés"), (4, "Favoris")
    ]
    
    // Clés des titres en favoris (pour afficher le cœur)
    private var favoriteKeys: Set<String> {
        Set(
            libraries
                .filter { $0.hasCategory(.favorite) }
                .flatMap(\.music)
                .map { key(title: $0.titre, artist: $0.artist.first?.nameArist ?? "") }
        )
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Récap")
                .font(.custom("Outfit-Bold", size: 40))
                .foregroundStyle(.redChord)
                .padding(.horizontal)
            
            filterBar
            layoutToggle
            
            content
        }
        .padding(.top)
        .background {
            Image("RaBackground")
                .resizable()
                .ignoresSafeArea()
        }
    }
    
    // MARK: - Filtres (pilule rouge)
    
    private var filterBar: some View {
        HStack(spacing: 0) {
            ForEach(filters, id: \.tag) { filter in
                let isOn = selectedFilter == filter.tag
                Button {
                    withAnimation(.snappy) { selectedFilter = filter.tag }
                } label: {
                    Text(filter.title)
                        .font(.custom("Outfit-Medium", size: 15))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(isOn ? .white : .purpleChord)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(isOn ? Color.redChord : .clear))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Capsule().fill(.white.opacity(0.35)))
        .padding(.horizontal)
    }
    
    // MARK: - Bascule liste / grille
    
    private var layoutToggle: some View {
        HStack(spacing: 10) {
            Spacer()
            HStack(spacing: 6) {
                toggleButton(icon: "list.bullet", active: !isGridView) { isGridView = false }
                toggleButton(icon: "square.grid.2x2.fill", active: isGridView) { isGridView = true }
            }
            .padding(4)
            .background(RoundedRectangle(cornerRadius: 10).fill(.white.opacity(0.35)))
        }
        .padding(.horizontal)
    }
    
    private func toggleButton(icon: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.snappy) { action() }
        } label: {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(active ? .redChord : .purpleChord.opacity(0.7))
                .frame(width: 34, height: 28)
                .background(RoundedRectangle(cornerRadius: 8).fill(active ? .white.opacity(0.7) : .clear))
        }
        .buttonStyle(.plain)
    }
    
    
    
    // MARK: - Contenu
    
    private var content: some View {
        let groups = groupedItems()
        let dates = groups.keys.sorted(by: >)
        
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                if dates.isEmpty {
                    Text("Rien à afficher pour le moment")
                        .font(.custom("Outfit-Regular", size: 16))
                        .foregroundStyle(.white.opacity(0.9))
                        .padding(.top, 20)
                }
                
                ForEach(dates, id: \.self) { date in
                    let items = groups[date] ?? []
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text(date.formatted(
                            .dateTime.day(.twoDigits).month(.twoDigits).year()
                            .locale(Locale(identifier: "fr_FR"))
                        ))
                        .font(.custom("Outfit-Medium", size: 15))
                        .foregroundStyle(.primary.opacity(0.8))
                        .padding(.horizontal, 4)
                        
                        if isGridView {
                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(items) { morceau in
                                    SongCellView(morceau: morceau, isFavorite: isFavorite(morceau))
                                }
                            }
                        } else {
                            VStack(spacing: 0) {
                                ForEach(Array(items.enumerated()), id: \.element.id) { index, morceau in
                                    SongRowView(morceau: morceau, isFavorite: isFavorite(morceau))
                                    if index < items.count - 1 {
                                        Divider()
                                            .overlay(.white.opacity(0.5))
                                            .padding(.horizontal, 12)
                                    }
                                }
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.white.opacity(0.28))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(.white.opacity(0.5), lineWidth: 1)
                                    )
                            )
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 110) // laisse la place à la TabBar
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    // MARK: - Données

    private func groupedItems() -> [Date: [LibraryViewModel.DisplayedLibraryItem]] {
        var groups = vm.groupedItems(from: libraries, for: selectedFilter)

        // Dans « Tout », on masque les entrées qui ne sont que des favoris (doublons)
        if selectedFilter == 1 {
            groups = groups.mapValues { items in
                items.filter { !($0.libraryInfo.category == [.favorite]) }
            }.filter { !$0.value.isEmpty }
        }
        return groups
    }

    private func isFavorite(_ item: LibraryViewModel.DisplayedLibraryItem) -> Bool {
        favoriteKeys.contains(key(title: item.songDetails.trackName, artist: item.songDetails.artistName))
    }

    private func key(title: String, artist: String) -> String {
        "\(title.lowercased())|\(artist.lowercased())"
    }
}   // ← fermeture de la struct LibraryView


// PREVIEW (avec données par défaut)

@MainActor
private func libraryPreviewContainer() -> ModelContainer {
    let container = try! ModelContainer(
        for: LibraryModel.self, Music.self, Artist.self, SongComment.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let context = container.mainContext

    func music(_ title: String, _ artist: String, _ album: String) -> Music {
        Music(
            titre: title,
            artist: [Artist(nameArist: artist, photoArtist: "")],
            album: album,
            genre: [], mood: [], moment: [], energie: [],
            image: ""
        )
    }

    let now = Int(Date().timeIntervalSince1970)
    let yesterday = now - 86_400
    let lastWeek = now - 7 * 86_400

    // Aujourd'hui : partagés
    context.insert(LibraryModel(addedDate: now, category: [.shared], music: [
        music("Flash", "Lomepal", "Flip"),
        music("Goosebumps", "Travis Scott", "Birds in the Trap"),
        music("Deux Frères", "PNL", "Deux frères")
    ]))

    // Aujourd'hui : reçus
    context.insert(LibraryModel(addedDate: now - 60, category: [.received], music: [
        music("Blinding Lights", "The Weeknd", "After Hours"),
        music("Midnight City", "M83", "Hurry Up, We're Dreaming"),
        music("Get Lucky", "Daft Punk", "Random Access Memories")
    ]))

    // Hier : reçus
    context.insert(LibraryModel(addedDate: yesterday, category: [.received], music: [
        music("Levitating", "Dua Lipa", "Future Nostalgia"),
        music("Redbone", "Childish Gambino", "Awaken, My Love!")
    ]))

    // Il y a une semaine : partagés
    context.insert(LibraryModel(addedDate: lastWeek, category: [.shared], music: [
        music("Antidote", "Travis Scott", "Rodeo"),
        music("Basique", "Orelsan", "La fête est finie")
    ]))

    // Favoris (ce sont ces titres qui affichent le cœur)
    context.insert(LibraryModel(addedDate: now, category: [.favorite], music: [
        music("Flash", "Lomepal", "Flip"),
        music("Midnight City", "M83", "Hurry Up, We're Dreaming")
    ]))

    return container
}

#Preview {
    LibraryView()
        .modelContainer(libraryPreviewContainer())
}
