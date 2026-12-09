//
//  PartageView.swift
//  RaChord
//
//  Created by apprenant05 on 07/12/2026.
//

import SwiftUI
import SwiftData


//MARK: PartageView

struct PartageView: View {
    
    @Environment(\.modelContext) private var modelContext
    @Environment(PreferencesStore.self) var preferencesStore

    @Query private var libraries: [LibraryModel]
    
    
    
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
    PartageView()             .environment(PreferencesStore())

  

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
//@AppStorage("userPreferences") private var savedPreferences = "[]"
