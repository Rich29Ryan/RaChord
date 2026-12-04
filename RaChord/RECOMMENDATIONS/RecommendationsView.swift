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

    @State private var vm = RecommendationsViewModel()
    @State private var dragOffset: CGFloat = 0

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
                        .padding(.horizontal)
                    }
                    .padding(.top)

                    Text("\(vm.people) te partage sa sélection du jour")
                        .padding(.horizontal)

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
                        VStack(spacing: 4) {
                            Slider(
                                value: $bindableVM.playedTrack,
                                in: vm.startTrack...max(vm.endTrack, vm.startTrack + 0.1)
                            )
                            .tint(.purpleChord)

                            HStack {
                                Text(vm.formatTime(vm.playedTrack))
                                Spacer()
                                Text(vm.formatTime(vm.endTrack))
                            }
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal)

                        // Commentaire
                        VStack(alignment: .leading, spacing: 6) {
                            Text(vm.people)
                                .bold()
                                .foregroundStyle(.purpleChord)

                            Text(vm.sentText.isEmpty ? vm.currentComment : vm.sentText)
                                .italic()

                            HStack {
                                if vm.isCommentSelected {
                                    TextField("Ajouter un commentaire...", text: $bindableVM.newCommentDraft)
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
                        .padding(.horizontal)
                        .padding(.bottom)
                    }
                }
            }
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
            swipeCardContent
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

    private var swipeCardContent: some View {
        ZStack {
            if let url = URL(string: vm.currentMusic.image), !vm.currentMusic.image.isEmpty {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure, .empty:
                        Color.gray.opacity(0.3)
                    @unknown default:
                        Color.gray.opacity(0.3)
                    }
                }
            } else {
                Color.gray.opacity(0.3)
            }

            LinearGradient(
                colors: [.yellowChord.opacity(0.6), .clear, .yellowChord.opacity(0.6)],
                startPoint: .top,
                endPoint: .bottom
            )

            Button {
                vm.togglePlay()
            } label: {
                Image(systemName: vm.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .foregroundStyle(.purpleChord)
                    .font(.system(size: 110))
            }

            VStack {
                Spacer()
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(vm.currentMusic.titre)
                            .font(.system(size: 28, weight: .semibold))
                        Text(vm.primaryArtistName)
                    }
                    .padding()
                    .foregroundStyle(.white)

                    Spacer()

                    ButtonFavorite(
                        music: vm.currentMusic,
                        isFavorite: vm.isMusicFavorite(vm.currentMusic, in: libraries),
                        action: {
                            var mutableLibraries = libraries
                            vm.toggleFavorite(vm.currentMusic, in: &mutableLibraries, context: modelContext)
                        }
                    )
                    .shadow(color: .black.opacity(0.5), radius: 5)
                    .padding()
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 400)
        .clipped()
    }
}

#Preview {
    RecommendationsView()
        .modelContainer(for: [LibraryModel.self], inMemory: true)
}
