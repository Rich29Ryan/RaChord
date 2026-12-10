//
//  RecapViewModel.swift
//  RaChord
//
//  Created by Apprenant 99 on 30/11/2026.
//

import Foundation
import Observation
import SwiftData

@Observable
class RecapViewModel{
    
    struct CardItem: Identifiable {
        let id = UUID()
        let song: ITunesSong
        let isRejected: Bool
    }
    
    var cards: [CardItem] = []
    func prepareRecap(from recommendationsVM: RecommendationsViewModel) {
        self.cards = recommendationsVM.receivedSelections.map {track in
            let itunesSong = track.toITunesSong()
            let rejected = recommendationsVM.deletedMusicIDs.contains(track.id)
            
            return CardItem(song: itunesSong, isRejected: rejected)
        }
    }
}
