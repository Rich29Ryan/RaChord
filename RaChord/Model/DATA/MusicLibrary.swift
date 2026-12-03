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
class Library {
    var id: UUID = UUID()//apple id
    var music: [Music] // bool est-il partagé ?, est-il favori ?
    var addedDate: Int
    var category: [Category]    
init(
            id: UUID = UUID(),
            addedDate: Int = Int(Date().timeIntervalSince1970),
            category: [Category] = [],
            music: [Music] = []
        ) {
            self.id = id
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

/*@Model
class UserDataModel {
    var musicLibrary: [Library]
    var allFavoriteMusics: [Library]
    var allReceivedMusics: [Library]
    var allSharedMusics: [Library]
    
    init(musicLibrary: [Library], allFavoriteMusics: [Library], allReceivedMusics: [Library], allSharedMusics: [Library]) {
        self.musicLibrary = musicLibrary
        self.allFavoriteMusics = allFavoriteMusics
        self.allReceivedMusics = allReceivedMusics
        self.allSharedMusics = allSharedMusics
    }
}*/
