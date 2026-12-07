//
//  dataITunes.swift
//  RaChord
//
//  Created by Apprenant 106 on 02/12/2026.
//

import Foundation
import SwiftData
import SwiftUI

struct ITunesResponse: Decodable {
    let resultCount: Int
    let results: [ITunesSong]
}

struct ITunesSong: Decodable, Identifiable {
    let trackId: Int
    let trackName: String
    let artistName: String
    let collectionName: String?
    let artworkUrl100: URL?
    let previewUrl: URL?
    
    var id: Int { trackId }
}

// MARK: - Modèles ajoutés pour la recherche d'artistes (ProfilView)

struct ITunesArtistResponse: Decodable {
    let resultCount: Int
    let results: [ITunesArtist]
}

struct ITunesArtist: Codable, Identifiable, Hashable {
    let artistId: Int
    let artistName: String
    let primaryGenreName: String?
    
    var id: Int { artistId }
}

