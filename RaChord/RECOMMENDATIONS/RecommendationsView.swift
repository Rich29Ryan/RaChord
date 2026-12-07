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
    @Environment(RecommendationsViewModel.self) private var vm
    @Query private var libraries: [LibraryModel]

    @State private var audioVM = AudioPreviewModel()
    @State private var dragOffset: CGFloat = 0

    init(viewModel: RecommendationsViewModel? = nil) {
        _vm = State(initialValue: viewModel ?? RecommendationsViewModel())
    }

    private let swipeThreshold: CGFloat = 100

    private var deleteProgress: CGFloat {
        min(max(-dragOffset / swipeThreshold, 0), 1)
    }

    private var nextProgress: CGFloat {
        min(max(dragOffset / swipeThreshold, 0), 1)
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
        @Bindable var bindableVM = vm

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            CapsuleGenre(title: currentMoodLabel)
                            CapsuleGenre(title: currentMomentLabel)
                            CapsuleGenre(title: currentGenreLabel)
                            CapsuleGenre(title: currentEnergyLabel)
                        }
                        .padding(.horizontal, 35)
                    }
                    .padding(.top)

                    Text("\(vm.people) te partage sa sélection du jour")
                        .padding(.horizontal, 35)

                    if vm.isFinished {
                        FinRecommendation(people: vm.people) {
                            dragOffset = 0
                            audioVM.pause()
                            vm.applyRecommendations(RecommendationsViewModel.defaultMusics(), peopleName: vm.people)
                        }
                        .padding(.horizontal)
                    } else {
                        swipeCardContainer
                            .padding(.horizontal)

                        // Slider de lecture
                        HStack(spacing: 10) {
                            Text(vm.formatTime(audioVM.playedSeconds))
                                .monospacedDigit()

                            Slider(
                                value: Binding(
                                    get: { audioVM.playedSeconds },
                                    set: { audioVM.playedSeconds = $0 }
                                ),
                                in: 0...max(audioVM.durationSeconds, 0.1),
                                onEditingChanged: { editing in
                                    audioVM.isSeeking = editing
                                    if !editing {
                                        audioVM.seek(to: audioVM.playedSeconds)
                                    }
                                }
                            )
                            .tint(.purpleChord)

                            Text(vm.formatTime(audioVM.durationSeconds))
                                .monospacedDigit()
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 35)
                        .padding(.top, 4)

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
                                       
                                        @Bindable var bindableVM = vm
                                        
                                        TextField("Écrire un commentaire...", text: $bindableVM.newCommentDraft)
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

                                        Text(vm.sentText) // ex. "Ff" ou "Gros coup de cœur !"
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
                            .padding(.horizontal, 35)
                            .padding(.top, 16)
                    }
                }
            }
            .onAppear {
                vm.applyDefaultRecommendationsIfNeeded()
            }
            .onDisappear {
                audioVM.pause()
                vm.pausePreview()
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
                        audioVM.pause()
                    } label: {
                        NavigationLink {
                            LibraryView()
                        } label: {
                            Text("Revenir plus tard")
                                .foregroundStyle(.redChord)
                        }
                    }
                }
            }
        }
    }

    private var swipeCardContainer: some View {
        ZStack {
            // Swipe vers la gauche : encart .redChord + icône et "Supprimer" à droite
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

            // Swipe vers la droite : encart .purpleChord + chevron et "Recommendation suivante" à gauche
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

            // Rectangle / pochette qui défile horizontalement sans pivoter
            Swipecard(
                music: vm.currentMusic,
                artistName: vm.primaryArtistName,
                audioVM: audioVM,
                isFavorite: vm.isMusicFavorite(vm.currentMusic, in: libraries),
                onToggleFavorite: {
                    var mutableLibraries = libraries
                    vm.toggleFavorite(
                        vm.currentMusic,
                        trackId: vm.trackId(for: vm.currentMusic),
                        in: &mutableLibraries,
                        context: modelContext
                    )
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
                        audioVM.pause()
                        vm.removeCurrentMusic()
                    } else if value.translation.width > swipeThreshold {
                        dragOffset = 0
                        audioVM.pause()
                        vm.advanceMusic()
                    } else {
                        dragOffset = 0
                    }
                }
        )
    }
}

#Preview {
    RecommendationsView()
        .environment(RecommendationsViewModel())
        .modelContainer(for: [LibraryModel.self], inMemory: true)
}
