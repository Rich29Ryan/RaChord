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
    /// Toutes les entrées contenant `.favorite` (même si elles ont aussi `.shared` ou `.received`)
    var favoriteEntries: [LibraryModel] {
        filter { $0.hasCategory(.favorite) }
    }

    /// Vérifie si `track` est présent dans au moins une entrée marquée `.favorite`
    func containsFavoriteMusic(_ track: Music) -> Bool {
        favoriteEntries.contains { $0.contains(track) }
    }

    /// Ajoute ou retire `track` de `.favorite` sans altérer les entrées partagées ou reçues
    mutating func toggleFavorite(
        _ track: Music,
        trackId: Int? = nil,
        context: ModelContext,
        addedDate: Int = Int(Date().timeIntervalSince1970)
    ) {
        // 1. Déjà en favoris -> retire le morceau de l'entrée `.favorite`
        if let favIndex = firstIndex(where: { $0.hasCategory(.favorite) && $0.contains(track) }) {
            self[favIndex].music.removeAll { $0.id == track.id }

            if self[favIndex].music.isEmpty {
                let emptyEntry = remove(at: favIndex)
                context.delete(emptyEntry)
            }
            return
        }

        // 2. Sinon -> ajoute dans une entrée existante dédiée uniquement à `.favorite`
        if let pureFavIndex = firstIndex(where: {
            $0.hasCategory(.favorite) && !$0.hasCategory(.shared) && !$0.hasCategory(.received)
        }) {
            self[pureFavIndex].music.append(track)
            self[pureFavIndex].addedDate = addedDate
        } else {
            // 3. Sinon -> crée une nouvelle entrée `.favorite` (préserve les `.shared` / `.received`)
            let newEntry = LibraryModel(
                trackId: trackId,
                addedDate: addedDate,
                category: [.favorite],
                music: [track]
            )
            context.insert(newEntry)
            append(newEntry)
        }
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
