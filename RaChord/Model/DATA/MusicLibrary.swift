//
//  LibrayModel.swift
//  RaChord
//
//  Created by apprenant05 on 02/12/2026.
//
import Foundation
import SwiftData

@Model
final class LibraryModel {
    @Attribute(.unique) var trackId: Int?   // id iTunes (ou id stable de secours)
    var addedDate: Int
    var category: [Category]?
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

// MARK: - Identifiant d'une chanson dans la bibliothèque

extension Music {
    /// Id iTunes si connu, sinon un id négatif STABLE calculé depuis titre + artiste.
    /// (`hashValue` ne convient pas : il change à chaque lancement.)
    var libraryId: Int {
        if let trackId { return trackId }
        let text = "\(titre.lowercased())|\(artist.first?.nameArist.lowercased() ?? "")"
        var hash: UInt64 = 5381
        for byte in text.utf8 { hash = (hash &* 33) &+ UInt64(byte) }
        return -Int(hash & 0x7FFF_FFFF_FFFF)
    }
}

// MARK: - Point d'entrée unique pour modifier la bibliothèque

extension ModelContext {

    func libraryEntry(for music: Music) -> LibraryModel? {
        let id: Int? = music.libraryId
        var descriptor = FetchDescriptor<LibraryModel>(
            predicate: #Predicate<LibraryModel> { $0.trackId == id }
        )
        descriptor.fetchLimit = 1
        return try? fetch(descriptor).first
    }

    /// Ajoute une catégorie à la chanson (crée l'entrée si elle n'existe pas).
    @discardableResult
    func addToLibrary(
        _ music: Music,
        as category: Category,
        date: Int = Int(Date().timeIntervalSince1970)
    ) -> LibraryModel {
        if let entry = libraryEntry(for: music) {
            if !entry.hasCategory(category) {
                entry.category = (entry.category ?? []) + [category]
            }
            // Un nouveau partage / une nouvelle réception remonte la chanson à aujourd'hui
            if category != .favorite {
                entry.addedDate = date
            }
            if entry.music.first?.previewUrl == nil, let url = music.previewUrl {
                entry.music.first?.previewUrl = url
            }
            return entry
        }

        let entry = LibraryModel(
            trackId: music.libraryId,
            addedDate: date,
            category: [category],
            music: [music]
        )
        insert(entry)
        return entry
    }

    /// Retire une catégorie. L'entrée est supprimée quand il ne lui en reste aucune.
    func removeFromLibrary(_ music: Music, category: Category) {
        guard let entry = libraryEntry(for: music) else { return }
        entry.category?.removeAll { $0 == category }
        if entry.category?.isEmpty ?? true {
            delete(entry)
        }
    }

    func toggleFavorite(_ music: Music) {
        if libraryEntry(for: music)?.hasCategory(.favorite) == true {
            removeFromLibrary(music, category: .favorite)
        } else {
            addToLibrary(music, as: .favorite)
        }
        try? save()
    }
    
    
}

// MARK: - Compatibilité avec RecommendationsViewModel

extension Array where Element == LibraryModel {
    var favoriteEntries: [LibraryModel] {
        filter { $0.hasCategory(.favorite) }
    }

    func containsFavoriteMusic(_ track: Music) -> Bool {
        let id = track.libraryId
        return contains { $0.hasCategory(.favorite) && $0.trackId == id }
    }

    func toggleFavorite(_ track: Music, context: ModelContext) {
        context.toggleFavorite(track)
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
