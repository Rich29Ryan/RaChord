////
////  ReceivedMusicSelection.swift
////  RaChord
////
////  Created by apprenant05 on 03/12/2026.
////
//
//import Foundation
//import SwiftData
//import Observation
//
//@Observable
//final class RecoSelectionViewModel {
//   
//    @MainActor
//func recevoirRecos(
//    profil: Profil?,
//    recommendationsVM: RecommendationsViewModel,
//    context: ModelContext
//) async {
//    guard let profil else { return }
//
//    isLoading = true
//    errorMessage = nil
//    defer { isLoading = false }
//
//    do {
//        let threeMusics = try await ITunesService.fetchThreeMusics(
//            humeur: humeur,
//            moment: moment,
//            energie: energie,
//            decouverte: decouverte,
//            genres: genres
//        )
//
//        guard !threeMusics.isEmpty else { return }
//
//        let newLibrary = Library(
//            addedDate: Int(Date().timeIntervalSince1970),
//            category: "received", // ou Category.received selon votre modèle Library
//            musics: threeMusics
//        )
//
//        context.insert(newLibrary)
//        profil.allReceivedMusics.append(newLibrary)
//        try context.save()
//
//        recommendationsVM.applyRecommendations(threeMusics)
//    } catch {
//        errorMessage = error.localizedDescription
//    }
//}
//}

//MARK: >>>> A mettre dans le fichier Envie View
//import SwiftUI
//import SwiftData
////
///struct EnviesView: View {
//    @Environment(\.modelContext) private var modelContext
//    @Environment(RecommendationsViewModel.self) private var recommendationsVM
//    @Query private var profils: [Profil]
//    @State private var vm = EnviesViewModel()
//
//    var body: some View {
//        ScrollView {
//            VStack(alignment: .leading, spacing: 16) {
//                // ... vos CardView existantes ...
//
//                PrimaryButton(title: vm.isLoading ? "Chargement..." : "Recevoir 3 reco !") {
//                    Task {
//                        await vm.recevoirRecos(
//                            profil: profils.first,
//                            recommendationsVM: recommendationsVM,
//                            context: modelContext
//                        )
//                    }
//                }
//                .disabled(vm.isLoading)
//                .frame(maxWidth: .infinity)
//            }
//            .padding()
//        }
//        .background(Color(.systemGroupedBackground))
//    }
//}
////    }
////}
