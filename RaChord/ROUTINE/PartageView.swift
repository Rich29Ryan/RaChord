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
    @Environment(RecommendationsViewModel.self) private var recommendationsVM
    @State private var process = DailyProcessViewModel()
    @State private var manager = ManageSongChoose()

    var body: some View {
        Group {
            switch process.currentStep {
            case .selectMusic:
                AddShare(onFinish: process.goToNextStep, manager: manager)
            case .commentMusic:
                CommentView(manager: manager)
            case .preferences:
                EnviesView()
            case .recommendations:
                RecommendationsView(viewModel: recommendationsVM)
            case .completed:
                RecapView(recommendationsVM: recommendationsVM)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

//MARK: Preview
#Preview {
    NavigationStack {
        PartageView()
    }
    .environment(AppSession())
    .environment(PreferencesStore())
    .environment(RecommendationsViewModel())
    .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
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
