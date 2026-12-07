//
//  MediaBridge.swift
//  RaChord
//

import Foundation
import SwiftData

// MARK: - 1. Music <-> ITunesSong (sans toucher aux structs/modèles)

extension Music {
    /// Convertit un `Music` vers un `ITunesSong` pour l'extrait audio ou la recherche iTunes.
    func toITunesSong(trackId: Int? = nil, previewUrl: URL? = nil) -> ITunesSong {
        let resolvedID = trackId ?? abs(titre.hashValue ^ (artist.first?.nameArist.hashValue ?? 0))
        return ITunesSong(
            trackId: resolvedID,
            trackName: titre,
            artistName: artist.first?.nameArist ?? "Artiste inconnu",
            collectionName: album,
            artworkUrl100: URL(string: image),
            previewUrl: previewUrl
        )
    }
}

extension ITunesSong {
    /// Convertit un `ITunesSong` vers votre modèle `Music` (avec vos enums existants).
    func toMusic(
        genre: [Genres] = [],
        mood: [Mood] = [],
        moment: [Moment] = [],
        energie: [Energy] = []
    ) -> Music {
        Music(
            titre: trackName,
            artist: [Artist(nameArist: artistName, photoArtist: "")],
            album: collectionName ?? "",
            genre: genre,
            mood: mood,
            moment: moment,
            energie: energie,
            image: artworkUrl100?.absoluteString ?? ""
        )
    }
}
