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
        profil: Profil?,
        recommendationsVM: RecommendationsViewModel,
        context: ModelContext
    ) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            // 1. Appel au service (assurez-vous que fetchThreeMusics existe dans ITunesService)
            let threeMusics = try await ITunesService.fetchThreeMusics(
                humeur: humeur,
                moment: moment,
                energie: energie,
                decouverte: decouverte,
                genres: genres
            )
            
            guard !threeMusics.isEmpty else {
                errorMessage = "Aucune musique trouvée pour ces critères."
                return
            }
            
            // 2. Sauvegarde dans SwiftData si un profil existe
            if let profil {
                let newLibrary = Library(
                    addedDate: Int(Date().timeIntervalSince1970),
                    category: "received", // À adapter si c'est un enum (ex: .received)
                    musics: threeMusics
                )
                context.insert(newLibrary)
                profil.allReceivedMusics.append(newLibrary)
                try context.save()
            }
            
            // 3. Mise à jour du ViewModel des recommandations et déclenchement de la navigation
            recommendationsVM.applyRecommendations(threeMusics)
            navigateToRecommendations = true
            
        } catch {
            errorMessage = "Erreur : \(error.localizedDescription)"
        }
    }
}

struct EnviesView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(RecommendationsViewModel.self) private var recommendationsVM
    @Query private var profils: [Profil]
    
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
                            profil: profils.first,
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
            RecommendationsView()
        }
    }
}

#Preview {
    NavigationStack {
        EnviesView()
            .modelContainer(for: [Profil.self, Library.self], inMemory: true)
            .environment(RecommendationsViewModel())
    }
}
