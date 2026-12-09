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
<<<<<<< HEAD
    
    @Environment(\.modelContext) private var modelContext
    @Environment(PreferencesStore.self) var preferencesStore
    @Environment(RecommendationsViewModel.self) private var recommendationsVM
=======
>>>>>>> main
    @State private var process = DailyProcessViewModel()
    @State private var manager = ManageSongChoose()
<<<<<<< HEAD
    
    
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
                    EnviesView(
                        onFinish: {
                            process.goToNextStep()
                        }
                    )

                case .recommendations:
                    RecommendationsView(
                        onFinish: {
                            process.goToNextStep()
                        }
                    )
                case .completed:
                    RecapView()
                    
                    
                    
                    
                }
=======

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
                RecommendationsView()
            case .completed:
                RecapView()
>>>>>>> main
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

//MARK: Preview
#Preview {
<<<<<<< HEAD
    PartageView()
        .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
        .environment(PreferencesStore())
        .environment(RecommendationsViewModel())
        .environment(AppSession())


    
=======
    NavigationStack {
        PartageView()
    }
    .environment(AppSession())
    .environment(PreferencesStore())
    .environment(RecommendationsViewModel())
    .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
}
>>>>>>> main

  

}
