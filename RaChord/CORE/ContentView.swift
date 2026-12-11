//
//  ContentView.swift
//  RaChord
//
//  Created by Apprenant 106 on 27/11/2026.
//
import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(AppSession.self) private var session
    @Environment(\.scenePhase) private var scenePhase
    @State private var didEvaluate = false

    var body: some View {
        ZStack {
            TabBar()

            if session.showsDailyShare {
                ShareView(
                    onStart: {
                        session.selectedTab = .partage
                        session.dismissDailyShare()
                    },
                    onFinish: {
                        session.selectedTab = .bibliotheque
                        session.dismissDailyShare()
                    }
                )
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: session.showsDailyShare)
        .onAppear {
            guard !didEvaluate else { return }
            didEvaluate = true
            session.evaluateDailyShare()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active && !session.showsDailyShare {
                session.evaluateDailyShare()
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(AppSession())
        .environment(RecommendationsViewModel())
        .environment(PreferencesStore())
        .environment(RecapViewModel())
        .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
}
