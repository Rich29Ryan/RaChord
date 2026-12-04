//
//  RecommendationsViewModel.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import Foundation
import Observation
import SwiftData

@Observable
final class RecommendationsViewModel {

    // MARK: - État de sélection et navigation

    var currentIndex = 0
    var isFinished = false

    var currentMusic: Music
    var selectedMusic1: Music
    var selectedMusic2: Music
    var selectedMusic3: Music
    var receivedSelections: [Music]
    var deletedMusicIDs: Set<PersistentIdentifier> = []

    private var hasCustomRecommendations = false

    var primaryArtistName: String {
        currentMusic.artist.first?.nameArist ?? ""
    }

    var currentComment: String {
        switch currentIndex {
        case 0: return comJeanne1
        case 1: return comJeanne2
        case 2: return comJeanne3
        default: return commentText
        }
    }

    // MARK: - Variables à ne pas modifier

    var isCommentSelected = false
    var newCommentDraft = ""
    var sentText = ""

    var isPlaying = false

    // en secondes
    var playedTrack: Double = 0
    var startTrack: Double = 0
    var endTrack: Double = 0.1

    // MARK: - Variables personnalisées

    var people = "Jeanne"
    var commentText = "Ma découverte de la semaine!!!"
    var comJeanne1 = "Ma découverte de la semaine!!!"
    var comJeanne2 = "Super morceau 🎶"
    var comJeanne3 = "Ca donne des good vibes 😃"

    init(currentMusic: Music? = nil) {
        let defaults = Self.defaultMusics()
        let first = currentMusic ?? defaults[0]
        let second = defaults[1]
        let third = defaults[2]

        self.currentMusic = first
        self.selectedMusic1 = first
        self.selectedMusic2 = second
        self.selectedMusic3 = third
        self.receivedSelections = [first, second, third]
    }

    // MARK: - Invariants

    func formatTime(_ seconds: Double) -> String {
        let totalSeconds = max(0, Int(seconds.rounded()))
        let minutes = totalSeconds / 60
        let remainingSeconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }

    // MARK: - Fonctions

    func applyDefaultRecommendationsIfNeeded() {
        guard !hasCustomRecommendations else { return }
        applyRecommendations(Self.defaultMusics(), markAsCustom: false)
    }

    func applyRecommendations(_ musics: [Music], peopleName: String? = nil, markAsCustom: Bool = true) {
        guard !musics.isEmpty else { return }

        if markAsCustom {
            hasCustomRecommendations = true
        }

        if let peopleName, !peopleName.isEmpty {
            people = peopleName
        }

        let fallback = musics.first!
        let first = musics[safe: 0] ?? fallback
        let second = musics[safe: 1] ?? fallback
        let third = musics[safe: 2] ?? fallback

        selectedMusic1 = first
        selectedMusic2 = second
        selectedMusic3 = third
        receivedSelections = [first, second, third]
        deletedMusicIDs.removeAll()

        currentIndex = 0
        isFinished = false
        currentMusic = first
        playedTrack = 0
        isPlaying = false
        sentText = ""
    }

    /// Passe à la musique suivante (index 0 -> 1 -> 2), puis affiche FinRecommendation après la 3e
    func advanceMusic() {
        moveToNextAvailableMusic(from: currentIndex + 1)
    }

    /// Marque le morceau courant comme supprimé et passe au suivant (ou FinRecommendation s'il n'en reste plus)
    func removeCurrentMusic() {
        if receivedSelections.indices.contains(currentIndex) {
            deletedMusicIDs.insert(receivedSelections[currentIndex].id)
        }
        moveToNextAvailableMusic(from: currentIndex + 1)
    }

    private func moveToNextAvailableMusic(from startIndex: Int) {
        playedTrack = 0
        isPlaying = false
        sentText = ""

        var idx = max(0, startIndex)
        while idx < receivedSelections.count {
            let candidate = receivedSelections[idx]
            if !deletedMusicIDs.contains(candidate.id) {
                currentIndex = idx
                currentMusic = candidate
                return
            }
            idx += 1
        }

        currentIndex = receivedSelections.count
        isFinished = true
    }

    // Commentaire
    func writeComment() {
        newCommentDraft = ""
        isCommentSelected.toggle()
    }

    func sendComment() {
        let trimmed = newCommentDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        sentText = trimmed
        newCommentDraft = ""
        isCommentSelected = false
    }

    // Favoris
    func isMusicFavorite(_ track: Music, in libraries: [LibraryModel]) -> Bool {
        libraries.containsFavoriteMusic(track)
    }

    func favoriteTracks(from libraries: [LibraryModel]) -> [Music] {
        libraries.favoriteEntries.flatMap(\.music)
    }

    func toggleFavorite(
        _ track: Music? = nil,
        in libraries: inout [LibraryModel],
        context: ModelContext
    ) {
        let target = track ?? currentMusic
        libraries.toggleFavorite(target, context: context)
        try? context.save()
    }

    // Autres
    func togglePlay() {
        isPlaying.toggle()
    }

    func comeBackLater() {}

    static func defaultMusics() -> [Music] {
        [
            Music(
                titre: "GOD'S PLAN",
                artist: [Artist(nameArist: "Drake", photoArtist: "")],
                album: "Scorpion",
                genre: [.rap],
                mood: [],
                moment: [],
                energie: [],
                image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQZaNVXxAIYGMfsJqr4Jf2bz5WZygK1KGdHBMe1zjntOA&s=10"
            ),
            Music(
                titre: "Blinding Lights",
                artist: [Artist(nameArist: "The Weeknd", photoArtist: "")],
                album: "After Hours",
                genre: [.pop],
                mood: [],
                moment: [],
                energie: [],
                image: ""
            ),
            Music(
                titre: "Levitating",
                artist: [Artist(nameArist: "Dua Lipa", photoArtist: "")],
                album: "Future Nostalgia",
                genre: [.pop],
                mood: [],
                moment: [],
                energie: [],
                image: ""
            )
        ]
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
