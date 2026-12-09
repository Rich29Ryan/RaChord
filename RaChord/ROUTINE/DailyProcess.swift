//
//  DailyProcess.swift
//  RaChord
//
//  Created by apprenant05 on 09/12/2026.
//

import Foundation
import SwiftData


// MARK: Partage Model

enum WorkflowStep: String, Codable {
    case selectMusic
    case preferences
    case recommendations
    case completed
}

struct DailyProcess: Codable {
    var date: Date
    var currentStep: WorkflowStep
    var selectedMusicIDs: [UUID]
    var preferences: Preferences
    var recommendations: [Recommendation]

    var isCompleted: Bool
}


struct Recommendation: Codable, Identifiable {
    var id: Int {
        iTunesID
    }
    var iTunesID: Int
    var comment: String
    var people: String
}





