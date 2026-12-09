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
    @Environment(AppSession.self) private var session
    @Query private var libraries: [LibraryModel]

    @State private var vm: RecommendationsViewModel
    @State private var dragOffset: CGFloat = 0
    @State private var audioVM = AudioPreviewModel()
    @State private var isAppearing = false

    init(viewModel: RecommendationsViewModel? = nil) {
        _vm = State(initialValue: viewModel ?? RecommendationsViewModel())
    }

    private let swipeThreshold: CGFloat = 100

    private var deleteProgress: Double {
        guard dragOffset < 0 else { return 0 }
        return min(Double(-dragOffset / swipeThreshold), 1.0)
    }

    private var nextProgress: Double {
        guard dragOffset > 0 else { return 0 }
        return min(Double(dragOffset / swipeThreshold), 1.0)
    }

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

    var body: some View {
        @Bindable var vm = vm

        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        CapsuleGenre(title: currentMoodLabel)
                        CapsuleGenre(title: currentMomentLabel)
                        CapsuleGenre(title: currentGenreLabel)
                        CapsuleGenre(title: currentEnergyLabel)
                    }
                }
                .padding(.top, 30)
                .padding(.horizontal, 20)

                Text("\(vm.people) te partage sa sélection du jour")
                    .padding(.horizontal, 20)
                    .padding(.bottom, 10)
                
                // Ecran swipe
                if vm.isFinished {
                    FinRecommendation(people: vm.people) {
                        dragOffset = 0
                        vm.applyRecommendations(RecommendationsViewModel.defaultMusics(), peopleName: vm.people)
                    }
                    .padding(.horizontal)
                    .transition(.scale.combined(with: .opacity))
                } else {
                    swipeCardContainer
                        .opacity(isAppearing ? 1 : 0)
                        .scaleEffect(isAppearing ? 1 : 0.92)
                        .offset(y: isAppearing ? 0 : 24)
                    
                    AudioPreview(audioVM: audioVM)
                        .padding(.horizontal, 20)
                        .disabled(audioVM.currentSong?.previewUrl == nil)
                        .task(id: vm.currentMusic.id) {
                            let music = vm.currentMusic
                            audioVM.load(song: music.toITunesSong(
                                previewUrl: music.previewUrl.flatMap { URL(string: $0) }
                            ))
                        }
                        .onDisappear {
                            audioVM.stopAndClear()
                        }
                    
                    // Commentaire
                    VStack (alignment: .leading){
                        Text("\(vm.people)")
                            .bold()
                            .foregroundStyle(.purpleChord)
                        Text (vm.commentText)
                            .italic()

                        ButtonComment(isSelected: vm.isCommentSelected) {
                            vm.writeComment()
                        }
                        .frame(maxWidth: .infinity, alignment: .topTrailing)
                        
                        // champs ecrire un commentaire
                        if vm.isCommentSelected {
                            HStack(spacing: 8) {
                                TextField("Écrire un commentaire...", text: $vm.newCommentDraft)
                                    .textFieldStyle(.roundedBorder)
                                    .onSubmit {
                                        vm.sendComment()
                                    }

                                Button {
                                    vm.sendComment()
                                } label: {
                                    Text("Envoyer")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule()
                                                .fill(vm.newCommentDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                                      ? Color.gray.opacity(0.4)
                                                      : Color.purpleChord)
                                        )
                                }
                                .buttonStyle(.plain)
                                .disabled(vm.newCommentDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                            .padding(.vertical)
                        }
                        ///
                        
                        if !vm.sentText.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 6) {
                                    Image(systemName: "arrowshape.turn.up.left.fill")
                                        .font(.caption2)
                                        .foregroundStyle(.purpleChord)
                                    Text("Ta réponse à \(vm.people)")
                                        .font(.footnote.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                }
                                
                                Text(vm.sentText)
                                    .font(.subheadline)
                                    .foregroundStyle(.primary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                            }
                            
                        }
                        
                    }
                    .safeAreaPadding()
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
            }
        }
        .onAppear {
            vm.applyDefaultRecommendationsIfNeeded()
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                isAppearing = true
            }
        }
        .onDisappear {
            vm.stopAndClearPlayer()
            isAppearing = false
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Pour toi")
                    .font(.custom("Outfit-Bold", size: 38))
                    .foregroundStyle(.redChord)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    withAnimation {                    session.showsDailyShare = false
                        session.selectedTab = .bibliotheque
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Terminer et aller à la bibliothèque")
            }
        }
            .onDisappear {
                vm.stopAndClearPlayer()
                isAppearing = false
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Pour toi")
                        .font(.custom("Outfit-Bold", size: 38))
                        .foregroundStyle(Color(.redChord))
                }
            }
        
    }

    private var swipeCardContainer: some View {
        ZStack {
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
                        vm.togglePreviewPlayback()
                    },
                onToggleFavorite: {
                    var mutableLibraries = libraries
                    vm.toggleFavorite(vm.currentMusic, in: &mutableLibraries, context: modelContext)
                }
            )
            .id(vm.currentMusic.id)
            .transition(.asymmetric(
                insertion: .scale(scale: 0.94).combined(with: .opacity),
                removal: .opacity
            ))
            .offset(x: dragOffset)
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: vm.currentMusic.id)
        .frame(maxWidth: .infinity)
        .frame(height: 400)
        .clipped()
        .simultaneousGesture(
            DragGesture(minimumDistance: 20)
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
}

// MARK: - Preview
#Preview {
    NavigationStack {
        RecommendationsView()
            .environment(AppSession())
            .environment(RecommendationsViewModel())
            .modelContainer(for: [LibraryModel.self, Music.self], inMemory: true)
    }
}
