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
    @Environment(RecommendationsViewModel.self) private var recommendationsVM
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
            }
            .navigationBarBackButtonHidden(true)
        }
    }

    }



//MARK: Preview
#Preview {
    PartageView()
        .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
        .environment(PreferencesStore())
        .environment(RecommendationsViewModel())
        .environment(AppSession())


    

  

}
