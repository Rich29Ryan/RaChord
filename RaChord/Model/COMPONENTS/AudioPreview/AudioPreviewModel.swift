//
//  AudioPreviewModel.swift
//  RaChord
//
//  Created by apprenant05 on 04/12/2026.
//

import Foundation
import SwiftData

@Model
final class AudioPreviewModel {
    var trackName: String
    var artistName: String
    var artworkURLString: String?
    var previewURLString: String?
    var trackViewURLString: String?
    var playedSeconds: Double
    var durationSeconds: Double
    var isFavorite: Bool
    var updatedAt: Date

    init(
        trackName: String,
        artistName: String,
        artworkURLString: String? = nil,
        previewURLString: String? = nil,
        trackViewURLString: String? = nil,
        playedSeconds: Double = 0,
        durationSeconds: Double = 30,
        isFavorite: Bool = false,
        updatedAt: Date = .now
    ) {
        self.trackName = trackName
        self.artistName = artistName
        self.artworkURLString = artworkURLString
        self.previewURLString = previewURLString
        self.trackViewURLString = trackViewURLString
        self.playedSeconds = playedSeconds
        self.durationSeconds = durationSeconds
        self.isFavorite = isFavorite
        self.updatedAt = updatedAt
    }

    var previewURL: URL? {
        guard let previewURLString else { return nil }
        return URL(string: previewURLString)
    }

    var artworkURL: URL? {
        guard let artworkURLString else { return nil }
        let highRes = artworkURLString.replacingOccurrences(of: "100x100bb", with: "600x600bb")
        return URL(string: highRes)
    }

    var trackViewURL: URL? {
        guard let trackViewURLString else { return nil }
        return URL(string: trackViewURLString)
    }
}
