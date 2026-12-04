//
//  RecommendationsViewModel.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import Foundation
import Observation

// 1. Ecoute musique
// 2. Boutons : delete, track before , track after > mettre un swiper ?
// 3. Mettre en favoris
// 4. Piste de lecture - slider
// 5. Ajouter un commentaire
// 6. Vue écran 1 : Si pas de musique après musique alors écran 2

@Observable
final class RecommendationsViewModel {

    // MARK: - Variables à ne pas modifier
    
    @State private var currentIndex = 0
        @State private var dragOffset: CGFloat = 0
        @State private var isSelected = false

        private var currentMusic: Music? {
            guard musics.indices.contains(currentIndex) else { return nil }
            return musics[currentIndex]

    var currentMusic: Music
    var selectedMusic1: Music
    var selectedMusic2: Music
    var selectedMusic3: Music
    var receivedSelections: [Music]

    var primaryArtistName: String {
        currentMusic.artist.first?.nameArist ?? ""
    }
    
    var isCommentSelected = false
    var newCommentDraft = ""
    var sentText = ""

    var isFavorite = false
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

    init(
        currentMusic: Music = Music(
            titre: "GOD'S PLAN",
            artist: [Artist(nameArist: "Drake", photoArtist: "")],
            album: "Scorpion",
            genre: [.rap],
            mood: [],
            moment: [],
            energie: [],
            image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQZaNVXxAIYGMfsJqr4Jf2bz5WZygK1KGdHBMe1zjntOA&s=10"
        )
    ) {
        self.currentMusic = currentMusic
        self.selectedMusic1 = currentMusic
        self.selectedMusic2 = currentMusic
        self.selectedMusic3 = currentMusic
        self.receivedSelections = [currentMusic, currentMusic, currentMusic]
    }

    // MARK: - Invariants

    func formatTime(_ seconds: Double) -> String {
        let totalSeconds = max(0, Int(seconds.rounded()))
        let minutes = totalSeconds / 60
        let remainingSeconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }

    // MARK: - Fonctions

    // Sélection de 3 musiques et placement du 1er morceau dans currentMusic
    func applyRecommendations(_ musics: [Music], peopleName: String? = nil) {
        guard !musics.isEmpty else { return }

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
        receivedSelections = Array(musics.prefix(3))
        currentMusic = first
        playedTrack = 0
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

    // Autres
    func toggleFavorite() {
        isFavorite.toggle()
    }

    func togglePlay() {
        isPlaying.toggle()
    }

    func comeBackLater() {}
    }

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
    
    
}
