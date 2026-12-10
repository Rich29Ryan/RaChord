//
//  RaChordLaunchView.swift
//  RaChord
//
//  Created by Apprenant 106 on 04/12/2026.
//

import SwiftUI
import SwiftData

/// À placer dans le WindowGroup de RaChord à la place de RootView().
struct RaChordLaunchView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(RecommendationsViewModel.self) private var recommendationsVM
    @Environment(PreferencesStore.self) private var preferencesStore
    @Environment(RecapViewModel.self) private var recapVM


    
    @State private var showsSplash = true
    @State private var showsProfile = false

    // 1. Durée de l'animation d'entrée des deux images (en secondes)
    private let entranceDuration: Double = 1.85
    // 2. Temps total d'affichage de l'écran de lancement avant de passer à la suite (en millisecondes)
    private let totalSplashDurationMs: Int = 2400

    var body: some View {
        ZStack {
            if showsSplash {
                RaChordSplashView(animationDuration: entranceDuration)
                    .transition(.opacity)
                    .task {
                        do {
                            try await Task.sleep(for: .milliseconds(totalSplashDurationMs))
                            withAnimation(.easeOut(duration: 0.35)) {
                                showsSplash = false
                            }
                        } catch {
                            // La vue a disparu avant la fin du splash.
                        }
                    }
            } else {
                RaChordOnboardingGate {
                    showsProfile = true
                } content: {
                    if showsProfile {
                        NavigationStack {
                            ProfilView()
                                .toolbar {
                                    ToolbarItem(placement: .confirmationAction) {
                                        Button("Continuer") {
                                            showsProfile = false
                                        }
                                        .tint(.purpleChord)
                                    }
                                }
                        }
                    } else {
                        ContentView()
                    }
                }
            }
        }
    }
}

private struct RaChordSplashView: View {
    let animationDuration: Double
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            Image("RaBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack(spacing: -220) {
                // Arrive depuis le HAUT de l'écran (-500 pt -> 0 pt)
                Image(.logoFBlcChord)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 420, height: 450)
                    .offset(y: isAnimating ? 0 : -500)
                    .opacity(isAnimating ? 1.0 : 0.0)
                    .accessibilityHidden(true)

                // Arrive depuis le BAS de l'écran (+500 pt -> 0 pt)
                Image(.raChordTitle)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 420, height: 450)
                    .offset(y: isAnimating ? 0 : 500)
                    .opacity(isAnimating ? 1.0 : 0.0)
                    .accessibilityLabel("RaChord")
                    .accessibilityAddTraits(.isHeader)
            }
            .offset(y: -15)
        }
        .onAppear {
            withAnimation(.spring(duration: animationDuration, bounce: 0.2)) {
                isAnimating = true
            }
        }
    }
}

#Preview {
    RaChordLaunchView()
        .environment(AppSession())
        .environment(RecommendationsViewModel())
        .environment(PreferencesStore())
        .environment(RecapViewModel())
        .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
}
