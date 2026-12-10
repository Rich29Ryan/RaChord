//
//  PartageView.swift
//  RaChord
//
//  Created by apprenant05 on 07/12/2026.
//

import SwiftUI
import SwiftData


//MARK: PartageView

import SwiftUI
import SwiftData

struct PartageView: View {
    @Environment(RecommendationsViewModel.self) private var recommendationsVM
    @Environment(\.scenePhase) private var scenePhase
    @Query private var libraries: [LibraryModel]

    @State private var process = DailyProcessViewModel()
    @State private var manager = ManageSongChoose()
    @State private var didRestoreRecos = false

    var body: some View {
        Group {
            switch process.currentStep {
            case .selectMusic:
                AddShare(onFinish: process.goToNextStep, manager: manager)
            case .commentMusic:
                CommentView(manager: manager, onFinish: process.goToNextStep)
            case .preferences:
                EnviesView(onFinish: process.goToNextStep)
            case .recommendations:
                RecommendationsView(onFinish: process.goToNextStep)
            case .completed:
                RecapView()
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear(perform: restoreReceivedIfNeeded)
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            if process.resetIfNewDay() {
                manager.clear()
                recommendationsVM.applyRecommendations(
                    RecommendationsViewModel.defaultMusics(),
                    markAsCustom: false
                )
            }
        }
    }

    /// Après un relancement de l'app : recharge les recos reçues du jour.
    private func restoreReceivedIfNeeded() {
        guard !didRestoreRecos else { return }
        didRestoreRecos = true
        guard process.currentStep == .recommendations || process.currentStep == .completed else { return }

        let startOfDay = Int(Calendar.current.startOfDay(for: .now).timeIntervalSince1970)
        let todayReceived = libraries
            .filter { $0.hasCategory(.received) && $0.addedDate >= startOfDay }
            .max { $0.addedDate < $1.addedDate }

        if let entry = todayReceived, !entry.music.isEmpty {
            recommendationsVM.applyRecommendations(entry.music)
        }
    }
}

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
