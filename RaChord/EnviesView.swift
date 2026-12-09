// EnviesView.swift
            // RaChord
            //
            // Created by claudine COR on 01/12/2026.
            //

            import SwiftUI
            import SwiftData
            import Observation


            //MARK: EnvieViewModel
            @Observable
            @MainActor
            final class EnviesViewModel {
                var humeur = 1.0
                var moment = 1.0
                var energie = 0.5
                var decouverte = 0.5
                var genres: Set<Genres> = [.electro]
                
                
                // Selected Preferences

<<<<<<< HEAD
                private var selectedMood: Mood {
                    let moods = Mood.allCases
                    return moods[clampedIndex(from: humeur, count: moods.count)]
                }
=======
    private var selectedCuriosity: Curiosity {
        let curiosities = Curiosity.allCases
        let index = decouverte * Double(max(curiosities.count - 1, 0))
        return curiosities[clampedIndex(from: index, count: curiosities.count)]
    }
    
    
    var isLoading = false
    var errorMessage: String?
    var navigateToRecommendations = false
    
    private let iTunesService = ITunesService()
    
    func recevoirRecos(
        recommendationsVM: RecommendationsViewModel,
        context: ModelContext
    ) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        let threeMusics = await fetchOrFallbackMusics()
        
        guard !threeMusics.isEmpty else {
            errorMessage = "Aucune musique trouvée pour ces critères."
            return
        }
        
        do {
            var libraries: [LibraryModel] = []
            libraries.add(threeMusics, to: .received, context: context)
            try context.save()
            
            recommendationsVM.applyRecommendations(threeMusics)
            navigateToRecommendations = true
        } catch {
            errorMessage = "Erreur : \(error.localizedDescription)"
        }
    }
    
    func reset() {
        humeur = 1.0
        moment = 1.0
        energie = 0.5
        decouverte = 0.5
        genres = [.electro]
        errorMessage = nil
        isLoading = false
        navigateToRecommendations = false
    }
    
    // Sauvegarde les preférences dans l'application pour les fois suivantes et pour revenir plus tard
    func savePreferences(to store: PreferencesStore) {

        let newPreferences = Preferences(
            humeur: selectedMood,
            moment: selectedMoment,
            energie: selectedEnergy,
            decouverte: selectedCuriosity,
            genres: Array(genres)
        )

        store.save(newPreferences)
    }
>>>>>>> main

                private var selectedMoment: Moment {
                    let moments = Moment.allCases
                    return moments[clampedIndex(from: moment, count: moments.count)]
                }

                private var selectedEnergy: Energy {
                    let energies = Energy.allCases
                    let index = energie * Double(max(energies.count - 1, 0))
                    return energies[clampedIndex(from: index, count: energies.count)]
                }

                private var selectedCuriosity: Curiosity {
                    let curiosities = Curiosity.allCases
                    let index = decouverte * Double(max(curiosities.count - 1, 0))
                    return curiosities[clampedIndex(from: index, count: curiosities.count)]
                }
                
                
                var isLoading = false
                var errorMessage: String?
                
                private let iTunesService = ITunesService()
                
                func recevoirRecos(
                    recommendationsVM: RecommendationsViewModel,
                    context: ModelContext
                ) async {
                    isLoading = true
                    errorMessage = nil
                    defer { isLoading = false }
                    
                    let threeMusics = await fetchOrFallbackMusics()
                    
                    guard !threeMusics.isEmpty else {
                        errorMessage = "Aucune musique trouvée pour ces critères."
                        return
                    }
                    
                    do {
                        context.insert(LibraryModel(category: [.received], music: threeMusics))
                        try context.save()
                        
                        recommendationsVM.applyRecommendations(threeMusics)
                    } catch {
                        errorMessage = "Erreur : \(error.localizedDescription)"
                    }
                }
                
                func reset() {
                    humeur = 1.0
                    moment = 1.0
                    energie = 0.5
                    decouverte = 0.5
                    genres = [.electro]
                    errorMessage = nil
                    isLoading = false
                }
                
                // Sauvegarde les preférences dans l'application pour les fois suivantes et pour revenir plus tard
                func savePreferences(to store: PreferencesStore) {

                    let newPreferences = Preferences(
                        humeur: selectedMood,
                        moment: selectedMoment,
                        energie: selectedEnergy,
                        decouverte: selectedCuriosity,
                        genres: Array(genres)
                    )

                    store.save(newPreferences)
                }

                
                func loadPreferences(from store: PreferencesStore) {

                    guard let savedPreferences = store.preferences else {
                        return
                    }

                    // Humeur
                    humeur = Double(
                        Mood.allCases.firstIndex(of: savedPreferences.humeur) ?? 0
                    )

                    // Moment
                    moment = Double(
                        Moment.allCases.firstIndex(of: savedPreferences.moment) ?? 0
                    )

                    // Énergie
                    let energyIndex = Energy.allCases.firstIndex(
                        of: savedPreferences.energie
                    ) ?? 0

                    energie = Double(energyIndex) /
                        Double(max(Energy.allCases.count - 1, 1))

                    // Découverte
                    let curiosityIndex = Curiosity.allCases.firstIndex(
                        of: savedPreferences.decouverte
                    ) ?? 0

                    decouverte = Double(curiosityIndex) /
                        Double(max(Curiosity.allCases.count - 1, 1))

                    // Genres
                    genres = Set(savedPreferences.genres)
                }
                
                
                // MARK: - Recherche iTunes avec secours local
                private func fetchOrFallbackMusics() async -> [Music] {
                    
                    // Construction de la recherche iTunes à partir des genres sélectionnés
                    let searchQuery = genres.isEmpty
                        ? "hits"
                        : genres.map(\.rawValue).joined(separator: " ")
                    
                    do {
                        let songs = try await iTunesService.searchSongs(searchQuery)
                        
                        // Conversion des résultats iTunes en objets Music avec pochette HD et extrait 30s
                        let onlineMusics = songs.compactMap { song -> Music? in
                            guard let previewUrl = song.previewUrl?.absoluteString else { return nil }
                            
                            let hdArtwork = song.artworkUrl100?
                                .absoluteString
                                .replacingOccurrences(of: "100x100bb", with: "600x600bb") ?? ""
                            let music = Music(
                                titre: song.trackName,
                                artist: [Artist(nameArist: song.artistName, photoArtist: "")],
                                album: song.collectionName ?? "Single",
                                genre: Array(genres),
                                mood: [selectedMood],
                                moment: [selectedMoment],
                                energie: [selectedEnergy],
                                image: hdArtwork
                            )
                            music.previewUrl = previewUrl // ⬅️ On assigne previewUrl juste après l'initialisation
                            return music

                        }
                        
                        if !onlineMusics.isEmpty {
                            // "Valeurs sûres" pioche dans le top populaire, "Surprend-moi" élargit aux 50 titres
                            let poolSize = max(3, Int(Double(onlineMusics.count) * max(0.15, decouverte)))
                            return Array(onlineMusics.prefix(poolSize).shuffled().prefix(3))
                        }
                    } catch {
                        print("⚠️ Réseau iTunes indisponible, bascule sur le catalogue local : \(error.localizedDescription)")
                    }
                    
                    // Plan de secours hors-ligne
                    return selectLocalMusic(mood: selectedMood, moment: selectedMoment, energy: selectedEnergy)
                }
                
                private func selectLocalMusic(mood: Mood, moment: Moment, energy: Energy) -> [Music] {
                    makeBaseMusics()
                        .map { music -> (music: Music, score: Double) in
                            let matchesGenre = !genres.isDisjoint(with: music.genre)
                            let score = (matchesGenre ? 2 * (1 - decouverte) : 0)
                                + (music.mood.contains(mood) ? 1 : 0)
                                + (music.moment.contains(moment) ? 1 : 0)
                                + (music.energie.contains(energy) ? 1 : 0)
                            return (music: music, score: score)
                        }
                        .sorted { $0.score > $1.score }
                        .prefix(3)
                        .map(\.music)
                }
                
                private func clampedIndex(from value: Double, count: Int) -> Int {
                    guard count > 0 else { return 0 }
                    return min(max(Int(value.rounded()), 0), count - 1)
                }
            }

            





//MARK: Struct
struct EnviesView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(RecommendationsViewModel.self) private var recommendationsVM
    @Environment(PreferencesStore.self) var preferencesStore
    
    let onFinish: () -> Void
    
    @State private var vm = EnviesViewModel()
    
    
    
    
    
    
//MARK: Body
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                headerSection
                humeurCard
                momentCard
                
                CardView(title: "Mes genres préférés") {
                    GenreCase(selection: $vm.genres)
                }
                
                energieCard
                decouverteCard
                
                if let errorMessage = vm.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
                
                PrimaryButton(title: vm.isLoading ? "Recherche sur iTunes..." : "Recevoir 3 reco !") {
                    Task {
                        vm.savePreferences(to: preferencesStore)

                        await vm.recevoirRecos(
                            recommendationsVM: recommendationsVM,
                            context: modelContext
                        )

                        if vm.errorMessage == nil {
                            onFinish()
                        }
                    }
                }
                .overlay(alignment: .leading) {
                    if vm.isLoading {
                        ProgressView()
                            .tint(.white)
                            .padding(.leading, 20)
                    }
                }
                .disabled(vm.isLoading)
                .animation(.easeInOut(duration: 0.2), value: vm.isLoading)
                .frame(maxWidth: .infinity)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .onAppear {
            vm.loadPreferences(from: preferencesStore)
        }
        .navigationBarBackButtonHidden(true)
    } // fin body
    
    
    
    
    //MARK: Variables
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Mes envies du jour")
                .font(.custom("Outfit-Bold", size: 40))
                .foregroundStyle(Color(.redChord))
            
            Text("Indique tes préférences pour recevoir tes recommandations personnalisées")
                .foregroundStyle(.secondary)
        }
    }
    
    private var humeurCard: some View {
        CardView(title: "Humeur") {
            Slider(value: $vm.humeur, in: 0...3, step: 1)
                .tint(.purpleChord)
            HStack {
                Image(.coolChord).resizable().frame(width: 20, height: 20)
                Spacer()
                Image(.happyChord).resizable().frame(width: 20, height: 20)
                Spacer()
                                Image(.seriousChord).resizable().frame(width: 20, height: 20)
                Spacer()
                Image(.sadChord).resizable().frame(width: 20, height: 20)
            }
        }
    }
    
    private var momentCard: some View {
        CardView(title: "Moment") {
            Slider(value: $vm.moment, in: 0...2, step: 1)
                .tint(.purpleChord)
            HStack {
                Image(.sunsetChord).resizable().frame(width: 25, height: 25)
                Spacer()
                Image(.sunChord).resizable().frame(width: 20, height: 20)
                Spacer()
                Image(.nightChord).resizable().frame(width: 20, height: 20)
                
            }
            .font(.title2)
        }
    }
    
    private var energieCard: some View {
        CardView(title: "Énergie") {
            Slider(value: $vm.energie, in: 0...1)
                .tint(.purpleChord)
            HStack {
                Text("Calme")
                Spacer()
                Text("Intense")
            }
            .font(.subheadline)
        }
    }
    
    private var decouverteCard: some View {
        CardView(title: "Découverte") {
            Slider(value: $vm.decouverte, in: 0...1)
                .tint(.purpleChord)
            HStack {
                Text("Valeurs sûres")
                Spacer()
                Text("Surprend-moi")
            }
            .font(.subheadline)
        }
    }
}


// MARK: Preview
#Preview {
    NavigationStack {
        EnviesView(onFinish: {})
    }
    .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
    .environment(AppSession())
    .environment(PreferencesStore())
    .environment(RecommendationsViewModel())

}


