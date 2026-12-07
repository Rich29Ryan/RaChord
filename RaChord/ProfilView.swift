//
//  ProfilView.swift
//  RaChord
//
//  Created by claudine COR on 30/11/2026.
//

import SwiftUI
import PhotosUI // Sélecteur de photos natif

struct ProfilView: View {
    // Stockages persistants (@AppStorage)
    @AppStorage("prenom") private var prenom = ""
    @AppStorage("avatarData") private var avatarSauvegardeData: Data?
    @AppStorage("artistesSauvegardesData") private var artistesSauvegardesData: Data?
    @AppStorage("genresSauvegardesData") private var genresSauvegardesData: Data?
    
    // État du mode (false = Lecture / true = Édition)
    @State private var isEditing = true
    
    // Gestion de la photo de profil
    @State private var photoSelectionnee: PhotosPickerItem?
    @State private var avatarDataActuelle: Data?
    
    // Données de l'interface
    @State private var genres: Set<Genres> = []
    @State private var recherche = ""
    @State private var artistesSelectionnes: [ITunesArtist] = []
    
    // Service API iTunes (utilise callITunes + dataITunes)
    @State private var itunesService = ITunesService()
    @State private var suggestionsAPI: [ITunesArtist] = []
    @State private var isLoading = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                // 1. EN-TÊTE : Titre rouge + Bouton pilule Annuler / Modifier
                HStack {
                    Text("Profil")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Color(.redChord))
                    
                    Spacer()
                    
                    Button {
                        withAnimation(.snappy) {
                            if isEditing {
                                chargerProfil()
                                suggestionsAPI = []
                                recherche = ""
                            }
                            isEditing.toggle()
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: isEditing ? "xmark" : "pencil")
                                .font(.caption.bold())
                                .foregroundStyle(.white)
                                .frame(width: 22, height: 22)
                                .background(
                                    Circle()
                                        .fill(isEditing ? Color(.redChord) : Color.purpleChord)
                                )
                            
                            Text(isEditing ? "Annuler" : "Modifier")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(isEditing ? Color(.redChord) : Color.purpleChord)
                        }
                        .padding(.leading, 8)
                        .padding(.trailing, 14)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(.white)
                                .overlay(
                                    Capsule()
                                        .stroke(
                                            (isEditing ? Color(.redChord) : Color.purpleChord).opacity(0.6),
                                            lineWidth: 1
                                        )
                                )
                        )
                    }
                }
                
                // 2. AVATAR (cliquable uniquement en mode édition pour changer la photo)
                Group {
                    if isEditing {
                        PhotosPicker(selection: $photoSelectionnee, matching: .images) {
                            ZStack(alignment: .bottomTrailing) {
                                avatarView
                                
                                // Badge caméra violet en bas à droite
                                Image(systemName: "camera.fill")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.white)
                                    .padding(10)
                                    .background(Circle().fill(Color.purpleChord))
                                    .overlay(Circle().stroke(.white, lineWidth: 2.5))
                                    .offset(x: -4, y: -4)
                            }
                        }
                    } else {
                        avatarView
                    }
                }
                .frame(maxWidth: .infinity)
                .onChange(of: photoSelectionnee) { _, nouvelItem in
                    Task {
                        if let data = try? await nouvelItem?.loadTransferable(type: Data.self),
                           let uiImage = UIImage(data: data),
                           // Compresse légèrement l'image pour un stockage fluide dans @AppStorage
                           let compressedData = uiImage.jpegData(compressionQuality: 0.75) {
                            await MainActor.run {
                                self.avatarDataActuelle = compressedData
                            }
                        }
                    }
                }
                
                // 3. SECTION PRÉNOM
                Text("Mon prénom")
                    .font(.headline)
                    .foregroundStyle(Color.yellowChord)
                
                if isEditing {
                    TextField("Ton prénom", text: $prenom)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray5))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.purpleChord, lineWidth: 1.5)
                                )
                        )
                } else {
                    Text(prenom.isEmpty ? "Non renseigné" : prenom)
                        .font(.body.weight(.medium))
                        .foregroundStyle(prenom.isEmpty ? .secondary : .primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray5))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.purpleChord, lineWidth: 1.5)
                        )
                    )
                }
                
                // 4. SECTION GENRES PRÉFÉRÉS
                Text("Mes genres préférés")
                    .font(.headline)
                    
                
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
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 10)], spacing: 10) {
                            ForEach(Array(genres), id: \.self) { genre in
                                Text(genre.rawValue)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity)
                                    .background(Capsule().fill(Color.yellowChord))
                            }
                        }
                    }
                }
                
                // 5. SECTION ARTISTES DU MOMENT
                Text("Mes artistes du moment")
                    .font(.headline)
                    .foregroundStyle(Color.yellowChord)
                
                VStack(alignment: .leading, spacing: 14) {
                    if isEditing {
                        HStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.purpleChord)
                            
                            TextField(
                                "",
                                text: $recherche,
                                prompt: Text("Rechercher un artiste...")
                                    .foregroundColor(.purpleChord.opacity(0.75))
                            )
                            .foregroundColor(.purpleChord)
                            .autocorrectionDisabled()
                            
                            if isLoading {
                                ProgressView()
                                    .tint(.purpleChord)
                            } else if !recherche.isEmpty {
                                Button {
                                    recherche = ""
                                    suggestionsAPI = []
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

.background(Capsule().fill(Color(.systemGray4)))
let suggestionsDisponibles = suggestionsAPI.filter { !artistesSelectionnes.contains($0) }
if !suggestionsDisponibles.isEmpty {
VStack(alignment: .leading, spacing: 0) {
ForEach(suggestionsDisponibles) { artist in
Button {
ajouterArtiste(artist)
} label: {
HStack {
VStack(alignment: .leading, spacing: 2) {
Text(artist.artistName)
.font(.subheadline.bold())
.foregroundStyle(.primary)
if let genre = artist.primaryGenreName {
Text(genre)
.font(.caption)
.foregroundStyle(.secondary)
}
}
Spacer()
Image(systemName: "plus.circle.fill")
.foregroundStyle(Color.purpleChord)
}
.padding(.vertical, 10)
.padding(.horizontal, 12)
}
if artist.id != suggestionsDisponibles.last?.id {
Divider()
}
}
}
.background(RoundedRectangle(cornerRadius: 10).fill(Color(.systemGray6)))
}
}
if artistesSelectionnes.isEmpty {
Text("Aucun artiste ajouté pour le moment")
.font(.subheadline)
.foregroundStyle(.secondary)
.frame(maxWidth: .infinity, alignment: .leading)
.padding(.horizontal, 4)
} else {
VStack(alignment: .leading, spacing: 8) {
ForEach(artistesSelectionnes) { artist in
HStack {
Image(systemName: "music.mic")
.foregroundStyle(Color.purpleChord)
VStack(alignment: .leading, spacing: 1) {
Text(artist.artistName)
.font(.subheadline.bold())
if let genre = artist.primaryGenreName {
Text(genre)
.font(.caption2)
.foregroundStyle(.secondary)
}
}
Spacer()
if isEditing {
Button {
withAnimation {
artistesSelectionnes.removeAll { $0.id == artist.id }
}
} label: {
Image(systemName: "trash")
.font(.caption)
.foregroundStyle(Color(.redChord))
}
}
}
.padding(10)
.background(Color(.systemGray4).opacity(0.6))
.cornerRadius(8)
}
}
}
}
.padding(16)
.background(
RoundedRectangle(cornerRadius: 12)
.fill(Color(.systemGray5))
.overlay(
RoundedRectangle(cornerRadius: 12)
.stroke(isEditing ? Color.purpleChord : Color.yellowChord, lineWidth: 1.5)
)
)
// 6. BOUTON ENREGISTRER (visible uniquement en mode édition)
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
if !prenom.isEmpty || !artistesSelectionnes.isEmpty || !genres.isEmpty || avatarDataActuelle != nil {
isEditing = false
}
}
.task(id: recherche) {
await rechercherSurITunes()
}
}
// Sous-vue de l'avatar (Photo personnalisée ou image par défaut)
@ViewBuilder
private var avatarView: some View {
Group {
if let data = avatarDataActuelle, let uiImage = UIImage(data: data) {
Image(uiImage: uiImage)
.resizable()
.scaledToFill()
} else {
Image("defaultProfilChord")
.resizable()
.scaledToFill()
}
}
.frame(width: 150, height: 150)
.background(Circle().fill(.white))
.clipShape(Circle())
.overlay(Circle().stroke(Color.yellowChord, lineWidth: 4))
}
// Sauvegarde et Chargement (@AppStorage)
private func sauvegarderProfil() {
avatarSauvegardeData = avatarDataActuelle
if let encodedArtistes = try? JSONEncoder().encode(artistesSelectionnes) {
artistesSauvegardesData = encodedArtistes
}
if let encodedGenres = try? JSONEncoder().encode(genres) {
genresSauvegardesData = encodedGenres
}
suggestionsAPI = []
recherche = ""
photoSelectionnee = nil
withAnimation(.snappy) {
isEditing = false
}
}
private func chargerProfil() {
avatarDataActuelle = avatarSauvegardeData
photoSelectionnee = nil
if let dataArtistes = artistesSauvegardesData,
let decodedArtistes = try? JSONDecoder().decode([ITunesArtist].self, from: dataArtistes) {
self.artistesSelectionnes = decodedArtistes
}
if let dataGenres = genresSauvegardesData,
let decodedGenres = try? JSONDecoder().decode(Set<Genres>.self, from: dataGenres) {
self.genres = decodedGenres
}
}
// Sélection et Recherche API iTunes
private func ajouterArtiste(_ artist: ITunesArtist) {
if !artistesSelectionnes.contains(artist) {
withAnimation {
artistesSelectionnes.append(artist)
}
}
suggestionsAPI = []
recherche = ""
}
private func rechercherSurITunes() async {
guard isEditing else { return }
let query = recherche.trimmingCharacters(in: .whitespacesAndNewlines)
guard !query.isEmpty else {
suggestionsAPI = []
return
}
try? await Task.sleep(for: .milliseconds(300))
guard !Task.isCancelled else { return }
isLoading = true
defer { isLoading = false }
do {
suggestionsAPI = try await itunesService.searchArtists(query)
} catch {
if !Task.isCancelled {
    print("❌ Erreur recherche iTunes : \(error)")
suggestionsAPI = []
}
}
}
}
#Preview { ProfilView() }

