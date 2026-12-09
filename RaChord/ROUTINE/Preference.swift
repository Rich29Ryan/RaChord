//
//  Preference.swift
//  RaChord
//
//  Created by apprenant05 on 09/12/2026.
//

import Foundation
import SwiftData


struct Preferences: Codable {
    var humeur: Mood
    var moment: Moment
    var energie: Energy
    var decouverte: Curiosity
    var genres: [Genres]
}
