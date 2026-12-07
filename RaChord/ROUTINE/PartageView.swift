//
//  PartageView.swift
//  RaChord
//
//  Created by apprenant05 on 07/12/2026.
//

import SwiftUI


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

struct Preferences: Codable {
    var humeur: Mood
    var moment: Moment
    var energie: Energy
    var decouverte: Curiosity
    var genres: [Genres]
}

//@AppStorage("userPreferences") private var savedPreferences = "[]"


struct Recommendation: Codable, Identifiable {
    var id: Int {
        iTunesID
    }
    var iTunesID: Int
    var comment: String
    var people: String
}


//MARK: PartageVM




//MARK: PartageView

struct PartageView: View {
    
    @EnvironmentObject var preferencesStore: PreferencesStore

    
    
    
    
    var body: some View {

        VStack {
            if preferencesStore.preferences != nil {
                    Text("Préférences chargées")
                } else {
                    Text("Aucune préférence enregistrée")
                }
            }
        
        
        
        } // Body

    }



//MARK: Preview
#Preview {
    PartageView()
        .environmentObject(PreferencesStore())

}


//
//DailyProcess    Date, étape actuelle, statut
//SharedMusic    Titres choisis par l'utilisateur
//Preferences    Préférences de recommandations
//ReceivedMusic    Suggestions reçues
//PartageVM    Gestion du workflow et sauvegarde
//
//
////
// A mettre dans EnvieView
//@EnvironmentObject var preferencesStore: PreferencesStore
//
//// Lors de la validation :
//preferencesStore.save(preferences)
