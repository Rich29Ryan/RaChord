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
    @State private var process = DailyProcessViewModel()
    @Query private var libraries: [LibraryModel]

    
    @State private var manager = ManageSongChoose()
    
    
    var body: some View {
        NavigationStack {
            Group {
                switch process.currentStep {

                case .selectMusic:
                    AddShare(
                        onFinish: {
                            process.goToNextStep()
                        },
                        manager: manager
                    )

                case .commentMusic:
                    CommentView(
                        manager: manager,
                        onFinish: {
                            process.goToNextStep()
                        }
                    )

                case .preferences:
                    Text("Préférences")

                case .recommendations:
                    Text("Recommandations")

                case .completed:
                    Text("Récapitulatif")
                }
            }
            .navigationBarBackButtonHidden(true)
        }
    }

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
