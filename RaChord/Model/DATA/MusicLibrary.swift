//
//  LibrayModel.swift
//  RaChord
//
//  Created by apprenant05 on 02/12/2026.
//

import Foundation
import SwiftData

@Model
final class LibraryModel { //changer en LibraryModel
    @Attribute(.unique) var trackId: Int? // id iTunes
    var addedDate: Int
    var category: [Category]? // choix enum plutot que des booléens
    var music: [Music]

    init(
        trackId: Int? = nil,
        addedDate: Int = Int(Date().timeIntervalSince1970),
        category: [Category]? = nil,
        music: [Music] = []
    ) {
        self.trackId = trackId
        self.addedDate = addedDate
        self.category = category
        self.music = music
    }

    func hasCategory(_ cat: Category) -> Bool {
        category?.contains(cat) == true
    }

    func contains(_ track: Music) -> Bool {
        music.contains { $0.id == track.id }
    }
}

enum Category: String, CaseIterable, Codable {
    case favorite = "Favoris"
    case shared = "Partagé"
    case received = "Reçu"
}

// MARK: - FAVORIS PAR CATÉGORIE (.favorite)


extension Array where Element == LibraryModel {
    var favoriteEntries: [LibraryModel] {
        filter { $0.hasCategory(.favorite) }
    }

    func containsFavoriteMusic(_ track: Music) -> Bool {
        favoriteEntries.contains { $0.contains(track) }
    }

    mutating func toggleFavorite(
        _ track: Music,
        trackId: Int? = nil,
        context: ModelContext,
        addedDate: Int = Int(Date().timeIntervalSince1970)
    ) {
        // 1. Déjà en favoris -> retire le morceau de l'entrée .favorite
        if let favIndex = firstIndex(where: { $0.hasCategory(.favorite) && $0.contains(track) }) {
            self[favIndex].music.removeAll { $0.id == track.id }

            if self[favIndex].music.isEmpty {
                let emptyEntry = remove(at: favIndex)
                context.delete(emptyEntry)
            }
            return
        }

        add([track], to: .favorite, trackId: trackId, context: context, addedDate: addedDate)
    }

    mutating func add(
        _ tracks: [Music],
        to category: Category,
        trackId: Int? = nil,
        context: ModelContext,
        addedDate: Int = Int(Date().timeIntervalSince1970)
    ) {
        guard !tracks.isEmpty else { return }

        switch category {
        case .favorite:
            var favoriteIDs = Set(favoriteEntries.flatMap { $0.music.map(\.id) })
            let newFavorites = tracks.filter { favoriteIDs.insert($0.id).inserted }
            guard !newFavorites.isEmpty else { return }

            if let entry = first(where: { $0.category == [.favorite] }) {
                entry.music.append(contentsOf: newFavorites)
                entry.addedDate = addedDate
                if let trackId {
                    entry.trackId = trackId
                }
                return
            }
            insertEntry(for: newFavorites, category: category, trackId: trackId, context: context, addedDate: addedDate)
        case .shared, .received:
            insertEntry(for: tracks, category: category, trackId: trackId, context: context, addedDate: addedDate)
        }
    }

    private mutating func insertEntry(
        for tracks: [Music],
        category: Category,
        trackId: Int?,
        context: ModelContext,
        addedDate: Int
    ) {
        let entry = LibraryModel(trackId: trackId, addedDate: addedDate, category: [category], music: tracks)
        context.insert(entry)
        append(entry)
    }
}

@Model
final class SongComment {
    @Attribute(.unique) var trackId: Int
    var text: String

    init(trackId: Int, text: String) {
        self.trackId = trackId
        self.text = text
    }
}
