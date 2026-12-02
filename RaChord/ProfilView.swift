//
//  ProfilView.swift
//  RaChord
//
//  Created by claudine COR on 30/11/2026.
//

import SwiftUI

// Modèles de données API iTunes
struct ArtistSearchResponse: Decodable {
    let results: [ArtistResult]
}

struct ArtistResult: Codable, Identifiable, Equatable {
    let artistId: Int
    let artistName: String
    let primaryGenreName: String?
    
    var id: Int { artistId }
}

// Vue Profil (Mode Lecture + Mode Édition)
struct ProfilView: View {
    // Stockages persistants (@AppStorage)
    @AppStorage("prenom") private var prenom = ""
    @AppStorage("artistesSauvegardesData") private var artistesSauvegardesData: Data?
    @AppStorage("genresSauvegardesData") private var genresSauvegardesData: Data?
    
    // État du mode (false = Lecture seule / true = Modification)
    @State private var isEditing = false
    
    // États des données de l'interface
    @State private var genres: Set<Genres> = []
    @State private var recherche = ""
    @State private var suggestionsArtistes: [ArtistResult] = []
    @State private var artistesSelectionnes: [ArtistResult] = []
    @State private var isLoading = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                // EN-TÊTE + BOUTON CLIQUABLE POUR MODIFIER
                HStack {
                    Text("Profil")
                        .font(.custom("Outfit-Bold", size: 40))
                        .foregroundStyle(Color(.redChord))
                    
                    Spacer()
                    
                    Button {
                        withAnimation(.easeInOut) {
                            if isEditing {
                                // Si on annule la modification, on recharge les infos sauvegardées
                                chargerProfil()
                                suggestionsArtistes = []
                                recherche = ""
                            }
                            isEditing.toggle()
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: isEditing ? "xmark.circle.fill" : "pencil.circle.fill")
                                .font(.system(size: 28))
                            Text(isEditing ? "Annuler" : "Modifier")
                                .font(.subheadline.bold())
                        }
                        .foregroundStyle(isEditing ? Color(.redChord) : Color.purpleChord)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(Color(.systemGray5))
                                .overlay(
                                    Capsule()
                                        .stroke(isEditing ? Color(.redChord) : Color.purpleChord, lineWidth: 1.5)
                                )
                        )
                    }
                }

                // AVATAR
                Image("avatar")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 150, height: 150)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.yellowChord, lineWidth: 4))
                    .frame(maxWidth: .infinity)

                // SECTION 1 : MON PRÉNOM
                Text("Mon prénom").font(.headline).foregroundStyle(Color.yellowChord)
                
                if isEditing {
                    TextField("Ton prénom", text: $prenom)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray5))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.purpleChord, lineWidth: 1.5)
                                )
                        )
                } else {
                    Text(prenom.isEmpty ? "Aucun prénom renseigné" : prenom)
                        .font(.title3.bold())
                        .foregroundStyle(prenom.isEmpty ? .secondary : .primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray5))
                        )
                }

                // SECTION 2 : MES GENRES PRÉFÉRÉS
                Text("Mes genres préférés").font(.headline).foregroundStyle(Color.yellowChord)
                
                if isEditing {
                    GenreCase(selection: $genres)
                } else {
                    if genres.isEmpty {
                        Text("Aucun genre sélectionné")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray5)))
                    } else {
                        // Affichage propre des genres enregistrés en mode lecture
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
                            ForEach(Array(genres), id: \.self) { genre in
                                Text(genre.rawValue)
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity)
                                    .background(Capsule().fill(Color.purpleChord))
                            }
                        }
                    }
                }

                // SECTION 3 : MES ARTISTES DU MOMENT
                Text("Mes artistes du moment").font(.headline).foregroundStyle(Color.yellowChord)
                
                VStack(spacing: 0) {
                    // Barre de recherche visible UNIQUEMENT en mode édition
                    if isEditing {
                        HStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.purpleChord)
                            
                            TextField(
                                "",
                                text: $recherche,
                                prompt: Text("Rechercher un artiste...").foregroundColor(.purpleChord)
                            )
                            .foregroundColor(.purpleChord)
                            .submitLabel(.search)
                            .onSubmit {
                                lancerRecherche()
                            }
                            
                            if isLoading {
                                ProgressView()
                                    .tint(.purpleChord)
                            } else if !recherche.isEmpty {
                                Button {
                                    recherche = ""
                                    suggestionsArtistes = []
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.purpleChord)
                                }
                            } else {
                                Image(systemName: "mic.fill")
                                    .foregroundColor(.purpleChord)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            Capsule()
                                .fill(Color(.systemGray4))
                        )
                        .padding(16)
                        
                        // Liste déroulante des suggestions API
                        if !suggestionsArtistes.isEmpty {
                            VStack(spacing: 0) {
                                ForEach(suggestionsArtistes) { artist in
                                    Button {
                                        ajouterArtiste(artist)
                                    } label: {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(artist.artistName)
                                                    .font(.subheadline.bold())
                                                    .foregroundColor(.primary)
                                                if let genre = artist.primaryGenreName {
                                                    Text(genre)
                                                        .font(.caption)
                                                        .foregroundColor(.secondary)
                                                }
                                            }
                                            Spacer()
                                            Image(systemName: "plus.circle.fill")
                                                .foregroundColor(.purpleChord)
                                        }
                                        .padding(.vertical, 10)
                                        .padding(.horizontal, 16)
                                    }
                                    


if artist != suggestionsArtistes.last {
Divider().padding(.horizontal, 16)
}
}
}
.background(Color(.systemGray6))
.cornerRadius(10)
.padding(.horizontal, 16)
.padding(.bottom, 12)
}
}
// Liste des artistes (affichée dans les deux modes)
if artistesSelectionnes.isEmpty {
Text("Aucun artiste ajouté pour le moment")
.font(.subheadline)
.foregroundStyle(.secondary)
.frame(maxWidth: .infinity, alignment: .leading)
.padding(16)
} else {
VStack(alignment: .leading, spacing: 8) {
ForEach(artistesSelectionnes) { artist in
HStack {
Image(systemName: "music.mic")
.foregroundColor(.purpleChord)
VStack(alignment: .leading, spacing: 1) {
Text(artist.artistName)
.font(.subheadline.bold())
if let genre = artist.primaryGenreName {
Text(genre)
.font(.caption2)
.foregroundColor(.secondary)
}
}
Spacer()
// La poubelle s'affiche uniquement en mode édition
if isEditing {
Button {
withAnimation {
artistesSelectionnes.removeAll { $0.id == artist.id }
}
} label: {
Image(systemName: "trash")
.font(.caption)
.foregroundColor(.redChord)
}
}
}
.padding(10)
.background(Color(.systemGray4).opacity(0.6))
.cornerRadius(8)
}
}
.padding(16)
}
}
.background(
RoundedRectangle(cornerRadius: 12)
.fill(Color(.systemGray5))
.overlay(
RoundedRectangle(cornerRadius: 12)
.stroke(isEditing ? Color.purpleChord : Color.clear, lineWidth: 1.5)
)
)
// BOUTON ENREGISTRER (visible uniquement en mode édition)
if isEditing {
PrimaryButton(title: "Enregistrer mes modifications") {
sauvegarderProfil()
}
.frame(maxWidth: .infinity)
.transition(.opacity.combined(with: .move(edge: .bottom)))
}
}
.padding()
}
.onAppear {
chargerProfil()
}
}
// Sauvegarde et Chargement (@AppStorage)
private func sauvegarderProfil() {
if let encodedArtistes = try? JSONEncoder().encode(artistesSelectionnes) {
artistesSauvegardesData = encodedArtistes
}
if let encodedGenres = try? JSONEncoder().encode(genres) {
genresSauvegardesData = encodedGenres
}
// Nettoyage de la recherche et retour automatique au mode Lecture
suggestionsArtistes = []
recherche = ""
withAnimation(.easeInOut) {
isEditing = false
}
}
private func chargerProfil() {
if let dataArtistes = artistesSauvegardesData,
let decodedArtistes = try? JSONDecoder().decode([ArtistResult].self, from: dataArtistes) {
self.artistesSelectionnes = decodedArtistes
}
if let dataGenres = genresSauvegardesData,
   let decodedGenres = try? JSONDecoder().decode(Set<Genres>.self, from: dataGenres) {
self.genres = decodedGenres
}
}
// Sélection et Recherche API iTunes
private func ajouterArtiste(_ artist: ArtistResult) {
if !artistesSelectionnes.contains(artist) {
withAnimation {
artistesSelectionnes.append(artist)
}
}
suggestionsArtistes = []
recherche = ""
}
private func lancerRecherche() {
guard !recherche.trimmingCharacters(in: .whitespaces).isEmpty else { return }
isLoading = true
Task {
do {
let results = try await searchArtists(query: recherche)
await MainActor.run {
self.suggestionsArtistes = results
self.isLoading = false
}
} catch {
await MainActor.run {
self.isLoading = false
}
}
}
}
func searchArtists(query: String) async throws -> [ArtistResult] {
let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
let url = URL(string: "https://itunes.apple.com/search")!
let (data, _) = try await URLSession.shared.data(from: url)
return try JSONDecoder().decode(ArtistSearchResponse.self, from: data).results
}
}
#Preview { ProfilView() }
