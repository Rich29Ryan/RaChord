//
//  RecommendationsView.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import SwiftUI
import SwiftData

struct RecommendationsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var libraries: [LibraryModel]
    
    //SWIPE
    
    @State private var vm = RecommendationsViewModel()
    @State private var dragOffset: CGFloat = 0
    /// mesure le déplacement horizontal de la carte musicale pendant un DragGesture
    
    private let swipeThreshold: CGFloat = 100
    /// distance horizontale minimale (en points SwiftUI) que l'utilisateur doit parcourir avec son doigt lors d'un DragGesture pour valider le swipe.
    
    private var deleteProgress: Double {
        guard dragOffset < 0 else { return 0 }
        return min(Double(-dragOffset / swipeThreshold), 1.0)
    }
    
    private var nextProgress: Double {
        guard dragOffset > 0 else { return 0 }
        return min(Double(dragOffset / swipeThreshold), 1.0)
    }
    
    
    // Barre de préférences
    
    private var currentMoodLabel: String {
        vm.currentMusic.mood.first.map(\.rawValue) ?? "Humeur"
    }
    
    private var currentMomentLabel: String {
        vm.currentMusic.moment.first.map(\.rawValue) ?? "Moment"
    }
    
    private var currentGenreLabel: String {
        vm.currentMusic.genre.first.map(\.rawValue) ?? "Genre"
    }
    
    private var currentEnergyLabel: String {
        vm.currentMusic.energie.first.map(\.rawValue) ?? "Énergie"
    }
    
    
    //MARK: BODY
    var body: some View {
        @Bindable var vm = vm
        
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    
                    // Barre de préférences
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            CapsuleGenre(title: currentMoodLabel)
                            CapsuleGenre(title: currentMomentLabel)
                            CapsuleGenre(title: currentGenreLabel)
                            CapsuleGenre(title: currentEnergyLabel)
                        }
                    }
                    .padding(.top, 30)
                    .padding(.horizontal, 35)
                    
                    // Phrase de partage de la sélection
                    Text("\(vm.people) te partage sa sélection du jour")
                        .padding(.horizontal, 35)
                        .padding(.bottom, 10)
                    
                    // Ecran swipe
                    if vm.isFinished {
                        FinRecommendation(people: vm.people) {
                            dragOffset = 0
                            vm.applyRecommendations(RecommendationsViewModel.defaultMusics(), peopleName: vm.people)
                        }
                        .padding(.horizontal)
                    } else {
                        swipeCardContainer
                            .padding(.horizontal)
                        
                        // Slider de lecture
                        HStack(spacing: 4) {
                            Slider(
                                value: $vm.playedTrack,
                                in: vm.startTrack...max(vm.endTrack, vm.startTrack + 0.1)
                            )
                            .tint(.purpleChord)
                            
                            Text(vm.formatTime(vm.playedTrack))
                            Text("/")
                            Text(vm.formatTime(vm.endTrack))
                            
                        }
                        .padding(.horizontal, 35)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        
                        // Commentaire
                        VStack(alignment: .leading, spacing: 6) {
                            Text(vm.people)
                                .bold()
                                .foregroundStyle(.purpleChord)
                            
                            Text(vm.sentText.isEmpty ? vm.currentComment : vm.sentText)
                                .italic()
                            
                            HStack {
                                if vm.isCommentSelected {
                                    TextField("Ajouter un commentaire...", text: $vm.newCommentDraft)
                                        .textFieldStyle(.roundedBorder)
                                    
                                    Button("Envoyer") {
                                        vm.sendComment()
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .tint(.purpleChord)
                                }
                                
                                Spacer()
                                
                                ButtonComment(isSelected: vm.isCommentSelected) {
                                    vm.writeComment()
                                }
                            }
                        }
                        .padding(.horizontal, 35)
                        .padding(.vertical)
                        // fin encart commentaire
                        
                        
                    }
                    // fin écran swipe
                    
                } // fin VStack
            } // Scrollview
            .onAppear {
                vm.applyDefaultRecommendationsIfNeeded()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Pour toi")
                        .font(.custom("Outfit-Bold", size: 40))
                        .foregroundStyle(Color(.redChord))
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        vm.comeBackLater()
                    } label: {
                        Text("Revenir plus tard")
                            .foregroundStyle(.redChord)
                    }
                }
            } // fin toolbar
            
        } // Navigation Stack
    } // Body
    
    
// MARK: Gestes
    private var swipeCardContainer: some View {
        ZStack {
            
            // Swipe vers la gauche
            if dragOffset < 0 {
                Rectangle()
                    .fill(Color.redChord.opacity(0.25 + (0.65 * deleteProgress)))
                    .overlay(alignment: .trailing) {
                        VStack(spacing: 6) {
                            Image(systemName: "trash.fill")
                                .font(.system(size: 32, weight: .bold))
                            Text("Supprimer")
                                .font(.headline)
                                .multilineTextAlignment(.center)
                        }
                        .foregroundStyle(.white)
                        .scaleEffect(0.85 + (0.25 * deleteProgress))
                        .padding(.trailing, 24)
                    }
            }

            // Swipe vers la droite
            if dragOffset > 0 {
                Rectangle()
                    .fill(Color.purpleChord.opacity(0.25 + (0.65 * nextProgress)))
                    .overlay(alignment: .leading) {
                        VStack(spacing: 6) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 32, weight: .bold))
                            Text("Recommendation\nsuivante")
                                .font(.headline)
                                .multilineTextAlignment(.center)
                        }
                        .foregroundStyle(.white)
                        .scaleEffect(0.85 + (0.25 * nextProgress))
                        .padding(.leading, 24)
                    }
            }

            Swipecard(
                music: vm.currentMusic,
                artistName: vm.primaryArtistName,
                isPlaying: vm.isPlaying,
                isFavorite: vm.isMusicFavorite(vm.currentMusic, in: libraries),
                onTogglePlay: {
                    vm.togglePlay()
                },
                onToggleFavorite: {
                    var mutableLibraries = libraries
                    vm.toggleFavorite(vm.currentMusic, in: &mutableLibraries, context: modelContext)
                }
            )
            .offset(x: dragOffset)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 400)
        .clipped()
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = value.translation.width
                }
                .onEnded { value in
                    if value.translation.width < -swipeThreshold {
                        dragOffset = 0
                        vm.removeCurrentMusic()
                    } else if value.translation.width > swipeThreshold {
                        dragOffset = 0
                        vm.advanceMusic()
                    } else {
                        dragOffset = 0
                    }
                }
        )
    }
    
} // fin struct

    
// MARK: Preview
#Preview {
    RecommendationsView()
        .modelContainer(for: [LibraryModel.self], inMemory: true)
}
