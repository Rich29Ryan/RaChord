//
//  RecommendationsViewModel.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import Foundation
import Observation



//1. Ecoute musique


//2. Boutons : delete, track before , track after > mettre un swiper ?


// 3. Mettre en favoris


// 4. Piste de lecture -  slider


// 5. Ajouter un commentaire


// 6. Vue écran 1 : Si pas de musique après musique alors écran 2


@Observable
final class RecommendationsViewModel {
    
    // MARK: données personnalisées
    
    
    var currentMusic = Music(
        titre: "GOD'S PLAN",
        artist: [Artist(nameArist: "Drake", photoArtist: "")],
        album: "Scorpion",
        genre: [.rap],
        mood: [],
        moment: [],
        energie: [],
        image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQZaNVXxAIYGMfsJqr4Jf2bz5WZygK1KGdHBMe1zjntOA&s=10"
    )
    
    var primaryArtistName: String {
        currentMusic.artist.first?.nameArist ?? ""
    }
    
    init() {}
    
    
//    // Variables à ne pas modifier
//    var selectedMusic1 : Music = currentMusic
//    var selectedMusic2 : Music = currentMusic
//    var selectedMusic3 : Music = currentMusic
//    
//    var receivedSelections : [Music] = [selectedMusic1, selectedMusic2, selectedMusic3]
//    
    
    //Variables à ne pas modifier
    var people = "Jeanne"
    var commentText = "Ma découverte de la semaine!!!"
    var comJeanne1 = "Ma découverte de la semaine!!!"
    var comJeanne2 = "Super morceau 🎶"
    var comJeanne3 = "Ca donne des good vibes 😃"
    
    var isCommentSelected = false
    var newCommentDraft = ""
    var sentText = ""
    
    var isFavorite = false
    var isPlaying = false
    
    // en secondes
    var playedTrack : Double = 0
    var startTrack : Double = 0
    var endTrack : Double = 0.30
    
    
    
    
    
    
    // MARK: invariants
    func formatTime(_ seconds: Double) -> String {
        let totalSeconds = max(0, Int(seconds.rounded()))
        let minutes = totalSeconds / 60
        let remainingSeconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }
    
    
    
    // MARK: fonctions
    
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
    
    
    func toggleFavorite() {
        isFavorite.toggle()
    }
    
    func togglePlay() {
        isPlaying.toggle()
        
        
    }
    
    
    
    
    func comeBackLater() {
        
    }
    
    
    
    
    
    
}
