//
//  callITunes.swift
//  RaChord
//
//  Created by Apprenant 106 on 02/12/2026.
//

import Foundation


@Observable
class ITunesService {

    func searchSongs(_ search: String) async throws -> [ITunesSong] {

        var components = URLComponents(
            string: "https://itunes.apple.com/search"
        )!

        components.queryItems = [
            URLQueryItem(name: "term", value: search),
            URLQueryItem(name: "media", value: "music"),
            URLQueryItem(name: "entity", value: "song"),
            URLQueryItem(name: "country", value: "FR"),
            URLQueryItem(name: "limit", value: "50")
        ]

        let url = components.url!

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoded = try JSONDecoder().decode(
            ITunesResponse.self,
            from: data
        )

        return decoded.results
    }
    // Méthode dédiée aux artistes pour ProfilView
    func searchArtists(_ search: String) async throws -> [ITunesArtist] {
        let trimmed = search.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        var components = URLComponents(
            string: "https://itunes.apple.com/search"
        )!

        components.queryItems = [
            URLQueryItem(name: "term", value: trimmed),
            URLQueryItem(name: "media", value: "music"),
            URLQueryItem(name: "entity", value: "musicArtist"),
            URLQueryItem(name: "country", value: "FR"),
            URLQueryItem(name: "limit", value: "10")
        ]

        let url = components.url!

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoded = try JSONDecoder().decode(
            ITunesArtistResponse.self,
            from: data
        )

        return decoded.results
    }
} // <-- Cette accolade ferme la classe ITunesService tout à la fin

