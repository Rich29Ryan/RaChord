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
    
    init() {
        print("PARTAGEVIEW : initialisation")
    }

    var body: some View {
        Group {
            
            let _ = print("Étape actuelle :", process.currentStep)
            
            switch process.currentStep {
            case .selectMusic:
                AddShare(onFinish: process.goToNextStep, manager: manager)
            case .commentMusic:
                CommentView(manager: manager, onFinish: process.goToNextStep)
            case .preferences:
                EnviesView( onFinish: process.goToNextStep)
            case .recommendations:
                RecommendationsView( onFinish: process.goToNextStep)
            case .completed:
                RecapView()
            }
        }
        .navigationBarBackButtonHidden(true)
        .onDisappear {
            print("PARTAGEVIEW : disparition")
        }
        .onAppear {
            print("PARTAGEVIEW : apparition")
        }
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
    .environment(RecapViewModel())
    .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
}
