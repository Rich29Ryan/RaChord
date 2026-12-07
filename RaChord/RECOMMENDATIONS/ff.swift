////
////  RecommendationsView.swift
////  RaChord
////
////  Created by apprenant05 on 04/12/2026.
////
//
//import SwiftUI
//import SwiftData
//
//struct RecommendationsView: View {
//    @Environment(\.modelContext) private var modelContext
//    @Environment(RecommendationsViewModel.self) private var vm
//    @Query private var libraries: [LibraryModel]
//
//    @State private var audioVM = AudioPreviewModel()
//    @State private var dragOffset: CGFloat = 0
//
//    private var currentMoodLabel: String {
//        vm.currentMusic.mood.first.map(\.rawValue) ?? "Humeur"
//    }
//
//    private var currentMomentLabel: String {
//        vm.currentMusic.moment.first.map(\.rawValue) ?? "Moment"
//    }
//
//    private var currentGenreLabel: String {
//        vm.currentMusic.genre.first.map(\.rawValue) ?? "Genre"
//    }
//
//    private var currentEnergyLabel: String {
//        vm.currentMusic.energie.first.map(\.rawValue) ?? "Énergie"
//    }
//
//    var body: some View {
//        @Bindable var bindableVM = vm
//
//        NavigationStack {
//            if vm.isFinished {
//                FinRecommendation()
//            } else {
//                ScrollView {
//                    VStack(alignment: .leading, spacing: 12) {
//                        // 1. Capsules (Humeur, Moment, Genre, Énergie)
//                        ScrollView(.horizontal, showsIndicators: false) {
//                            HStack(spacing: 8) {
//                                CapsuleGenre(title: currentMoodLabel)
//                                CapsuleGenre(title: currentMomentLabel)
//                                CapsuleGenre(title: currentGenreLabel)
//                                CapsuleGenre(title: currentEnergyLabel)
//                            }
//                            .padding(.horizontal)
//                        }
//                        .padding(.top, 4)
//
//                        // 2. Phrase
//                        Text("\(vm.people) te partage sa sélection du jour")
//                            .font(.title2.bold())
//                            .padding(.horizontal)
//
//                        // 3. Commentaire + bouton +
//                        HStack(spacing: 12) {
//                            if !vm.sentText.isEmpty {
//                                Text(vm.sentText)
//                                    .font(.subheadline)
//                                    .frame(maxWidth: .infinity, alignment: .leading)
//                            } else if !vm.currentComment.isEmpty {
//                                Text(vm.currentComment)
//                                    .font(.subheadline)
//                                    .foregroundStyle(.secondary)
//                                    .frame(maxWidth: .infinity, alignment: .leading)
//                            } else {
//                                Spacer()
//                            }
//
//                            ButtonComment(
//                                isSelected: vm.isCommentSelected,
//                                action: { vm.writeComment() }
//                            )
//                        }
//                        .padding(.horizontal)
//
//                        if vm.isCommentSelected {
//                            VStack(spacing: 8) {
//                                TextField("Écrire un commentaire...", text: $bindableVM.newCommentDraft)
//                                    .textFieldStyle(.roundedBorder)
//
//                                HStack {
//                                    Spacer()
//                                    Button("Envoyer") {
//                                        vm.sendComment()
//                                    }
//                                    .buttonStyle(.borderedProminent)
//                                    .tint(.purpleChord)
//                                }
//                            }
//                            .padding(.horizontal)
//                        }
//
//                        // 4. Swipecard
//                        ZStack {
//                            Swipecard(
//                                music: vm.currentMusic,
//                                artistName: vm.primaryArtistName,
//                                audioVM: audioVM,
//                                isFavorite: vm.isMusicFavorite(vm.currentMusic, in: libraries),
//                                onToggleFavorite: {
//                                    var mutableLibraries = libraries
//                                    vm.toggleFavorite(
//                                        vm.currentMusic,
//                                        trackId: vm.trackId(for: vm.currentMusic),
//                                        in: &mutableLibraries,
//                                        context: modelContext
//                                    )
//                                }
//                            )
//                            .offset(x: dragOffset)
//                            .rotationEffect(.degrees(Double(dragOffset / 25)))
//                            .gesture(
//                                DragGesture()
//                                    .onChanged { value in
//                                        dragOffset = value.translation.width
//                                    }
//                                    .onEnded { value in
//                                        let action = vm.resolveSwipeAction(translationWidth: value.translation.width)
//                                        withAnimation(.spring()) {
//                                            dragOffset = 0
//                                        }
//                                        vm.performSwipeAction(action)
//                                    }
//                            )
//                        }
//                        .clipped()
//                        .padding(.horizontal)
//
//                        // 5. Slider seul (sans bouton à côté)
//                        HStack(spacing: 10) {
//                            Text(vm.formatTime(vm.playedTrack))
//                                .monospacedDigit()
//
//                            Slider(
//                                value: $bindableVM.playedTrack,
//                                in: 0...max(vm.endTrack, 0.1),
//                                onEditingChanged: { editing in
//                                    vm.isSeeking = editing
//                                    if !editing {
//                                        vm.seekPreview(to: vm.playedTrack)
//                                    }
//                                }
//                            )
//                            .tint(.purpleChord)
//
//                            Text(vm.formatTime(vm.endTrack))
//                                .monospacedDigit()
//                        }
//                        .font(.caption)
//                        .foregroundStyle(.secondary)
//                        .padding(.horizontal, 35)
//                        .padding(.top, 4)
//                    }
//                    .padding(.bottom)
//                }
//                .navigationTitle("Recommandations")
//                .onAppear {
//                    vm.applyDefaultRecommendationsIfNeeded()
//                }
//                .onDisappear {
//                    vm.pausePreview()
//                }
//            }
//        }
//    }
//}
//
//#Preview {
//    RecommendationsView()
//        .environment(RecommendationsViewModel())
//        .modelContainer(for: [LibraryModel.self, Music.self], inMemory: true)
//}
