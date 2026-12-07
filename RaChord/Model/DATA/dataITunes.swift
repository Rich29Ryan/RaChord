//
//  dataITunes.swift
//  RaChord
//
//  Created by Apprenant 106 on 02/12/2026.
//

import Foundation
import SwiftData
import SwiftUI

import Foundation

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


