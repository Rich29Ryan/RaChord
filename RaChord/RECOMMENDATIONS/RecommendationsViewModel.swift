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
    
    var people = "Jeanne"
    var commentText = "Ma découverte de la semaine!!!"
    var isCommentSelected = false
    var isFavorite = false
    var isPlaying = false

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

    
    var playedTrack : Double = 0
    var startTrack : Double = 0
    var endTrack : Double = 0
    
    
    
    var primaryArtistName: String {
        currentMusic.artist.first?.nameArist ?? ""
    }

    func writeComment() {
//        writeComment.toggle()
    }
    
    func sendComment() {
//        sendComment.toggle()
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
