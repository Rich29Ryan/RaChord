//
//  MusicLibrary.swift
//  RaChord
//
//  Created by apprenant05 on 02/12/2026.
//

import Foundation
import SwiftData

// Bibliothèque des musiques partagées et reçues

@Model
final class Library { //changer en LibraryModel
    var trackId: Int? // id iTunes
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

    func contains(_ track: Music) -> Bool {
        music.contains { $0.id == track.id }
    }
}
 

enum Category: String, CaseIterable, Codable {
    case favorite = "Favoris"
    case shared = "Partagé"
    case received = "Reçu"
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
