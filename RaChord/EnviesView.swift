//
//  EnviesView.swift
//  RaChord
//
//  Created by claudine COR on 01/12/2026.
//

import SwiftUI
import SwiftData
import Observation

@Observable
final class EnviesViewModel {
    // Valeurs des sliders (corrigées pour correspondre aux plages indiquées en commentaire)
    var humeur = 1.0      // 0...3
    var moment = 1.0      // 0...2
    var energie = 0.5     // 0...1
    var decouverte = 0.5  // 0...1
    var genres: Set<Genres> = [.electro]
    
    // États pour la gestion de l'interface et de la navigation
    var isLoading = false
    var errorMessage: String?
    var navigateToRecommendations = false
    
    @MainActor
    func recevoirRecos(
        recommendationsVM: RecommendationsViewModel,
        context: ModelContext
    ) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            let threeMusics = selectMusic()

            guard !threeMusics.isEmpty else {
                errorMessage = "Aucune musique trouvée pour ces critères."
                return
            }
            
            context.insert(LibraryModel(category: [.received], music: threeMusics))
            try context.save()

            recommendationsVM.applyRecommendations(threeMusics)
            navigateToRecommendations = true
            
        } catch {
            errorMessage = "Erreur : \(error.localizedDescription)"
        }
    }

    private func selectMusic() -> [Music] {
        let moods: [Mood] = [.happy, .sad, .angry, .neutral]
        let mood = moods[min(max(Int(humeur.rounded()), 0), moods.count - 1)]
        let moments = Moment.allCases
        let selectedMoment = moments[min(max(Int(moment.rounded()), 0), moments.count - 1)]
        let energies = Energy.allCases
        let energyIndex = Int((energie * Double(energies.count - 1)).rounded())
        let energy = energies[min(max(energyIndex, 0), energies.count - 1)]

        let ranked = makeBaseMusics().map { music in
            let matchesGenre = !genres.isDisjoint(with: music.genre)
            let score = (matchesGenre ? 2 * (1 - decouverte) : 0)
                + (music.mood.contains(mood) ? 1 : 0)
                + (music.moment.contains(selectedMoment) ? 1 : 0)
                + (music.energie.contains(energy) ? 1 : 0)
            return (music: music, score: score)
        }

        return ranked.sorted { $0.score > $1.score }.prefix(3).map(\.music)
    }
}

struct EnviesView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(RecommendationsViewModel.self) private var recommendationsVM
    
    @State private var vm = EnviesViewModel()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Mes envies du jour")
                    .font(.custom("Outfit-Bold", size: 40))
                    .foregroundStyle(Color(.redChord))
                
                Text("Indique tes préférences pour recevoir tes recommandations personnalisées")
                    .foregroundStyle(.secondary)
                
                // Humeur (plage 0...3 ajoutée)
                CardView(title: "Humeur") {
                    Slider(value: $vm.humeur, in: 0...3, step: 1)
                        .tint(.purpleChord)
                    HStack {
                        Image(.happy).resizable().frame(width: 20, height: 20)
                        Spacer()
                        Image(.sad).resizable().frame(width: 20, height: 20)
                        Spacer()
                        Image(.angry).resizable().frame(width: 20, height: 20)
                    }
                }
                
                // Moment (plage 0...2 ajoutée)
                CardView(title: "Moment") {
                    Slider(value: $vm.moment, in: 0...2, step: 1)
                        .tint(.purpleChord)
                    HStack {
                        Image(systemName: "sunrise.fill")
                        Spacer()
                        Image(systemName: "sun.max.fill")
                        Spacer()
                        Image(systemName: "moon.stars.fill")
                    }
                    .font(.title2)
                }
                
                // Genres
                CardView(title: "Mes genres préférés") {
                    GenreCase(selection: $vm.genres)
                }
                
                // Énergie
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
                
                // Découverte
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
                
                // Affichage d'une éventuelle erreur
                if let errorMessage = vm.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
                
                // Bouton d'action asynchrone
                PrimaryButton(title: vm.isLoading ? "Chargement..." : "Recevoir 3 reco !") {
                    Task {
                        await vm.recevoirRecos(
                            recommendationsVM: recommendationsVM,
                            context: modelContext
                        )
                    }
                }
                .disabled(vm.isLoading)
                .frame(maxWidth: .infinity)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        // Navigation automatique vers RecommendationsView quand navigateToRecommendations passe à true
        .navigationDestination(isPresented: $vm.navigateToRecommendations) {
            RecommendationsView(viewModel: recommendationsVM)
        }
    }
}

#Preview {
    NavigationStack {
        EnviesView()
            .modelContainer(for: [LibraryModel.self], inMemory: true)
            .environment(RecommendationsViewModel())
    }
}
