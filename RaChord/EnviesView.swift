//
//  EnviesView.swift
//  RaChord
//
//  Created by claudine COR on 01/12/2026.
//

import SwiftUI

import Observation

@Observable
final class EnviesViewModel {
    var humeur = 1.0        // 0...3 (4 crans)
    var moment = 1.0        // 0...2 (matin, jour, soir)
    var energie = 0.5       // 0...1
    var decouverte = 0.5    // 0...1
    var genres: Set<Genres> = [.electro]

    let tousLesGenres = ["Soul", "Pop", "Electro", "Rock", "Jazz"]

    func recevoirRecos() {
    
    }
}




struct EnviesView: View {
    @State private var vm = EnviesViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Mes envies du jour")
                    .font(.custom("Outfit-Bold", size: 40))
                    .foregroundStyle(Color(.redChord))
                Text("Indique tes préférences pour recevoir tes recommandations personnalisées")
                    .foregroundStyle(.secondary)

                CardView(title: "Humeur") {
                    Slider(value: $vm.humeur, in: 0...3, step: 1)
                        .tint(.purpleChord)
                    HStack {
                        Image(systemName: "sunrise.fill")
                        Spacer()
                        Image(systemName: "sun.max.fill")
                        Spacer()
                        Image(systemName: "moon.stars.fill")
                    }
                }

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

                CardView(title: "Mes genres préférés") {
                    GenreCase(selection: $vm.genres)
                }

                CardView(title: "Énergie") {
                    Slider(value: $vm.energie).tint(.purpleChord)
                    HStack { Text("Calme"); Spacer(); Text("Intense") }
                        .font(.subheadline)
                }

                CardView(title: "Découverte") {
                    Slider(value: $vm.decouverte).tint(.purpleChord)
                    HStack { Text("Valeurs sûres"); Spacer(); Text("Surprend-moi") }
                        .font(.subheadline)
                }

                PrimaryButton(title: "Recevoir 3 reco !") { vm.recevoirRecos() }
                    .frame(maxWidth: .infinity)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }
}

#Preview { EnviesView() }
