import PhotosUI
import SwiftUI

struct RaChordProfileForm: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("prenom") private var savedFirstName = ""
    @AppStorage("nom") private var savedLastName = ""
    @AppStorage("avatarData") private var savedAvatar: Data?
    @AppStorage("artistesSauvegardesData") private var savedArtists: Data?
    @AppStorage("genresSauvegardesData") private var savedGenres: Data?

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var avatar: Data?
    @State private var photo: PhotosPickerItem?
    @State private var genres: Set<Genres> = []
    @State private var artists: [ITunesArtist] = []
    @State private var query = ""
    @State private var results: [ITunesArtist] = []
    @State private var isSearching = false
    @State private var searchError: String?
    @State private var isLoadingPhoto = false
    @State private var photoError: String?
    @State private var saveError = false

    private let service = ITunesService()
    let onSave: () -> Void

    var body: some View {
        Form {
            Section("Identité") {
                TextField("Prénom", text: $firstName)
                    .textContentType(.givenName)
                TextField("Nom (facultatif)", text: $lastName)
                    .textContentType(.familyName)
                PhotosPicker(selection: $photo, matching: .images) {
                    HStack(spacing: 12) {
                        Group {
                            if let avatar, let image = UIImage(data: avatar) {
                                Image(uiImage: image).resizable().scaledToFill()
                            } else {
                                Image("defaultProfilChord").resizable().scaledToFill()
                            }
                        }
                        .frame(width: 44, height: 44)
                        .clipShape(Circle())
                        .accessibilityHidden(true)

                        Text("Choisir une photo")
                        if isLoadingPhoto {
                            ProgressView()
                        }
                    }
                }
                if let photoError {
                    Text(photoError).foregroundStyle(.secondary)
                }
            }

            Section("Genres préférés") {
                GenreCase(selection: $genres)
            }

            Section("Artistes préférés") {
                TextField("Rechercher un artiste", text: $query)
                    .autocorrectionDisabled()

                ForEach(artists) { artist in
                    Button(role: .destructive) {
                        artists.removeAll { $0.id == artist.id }
                    } label: {
                        Label(artist.artistName, systemImage: "minus.circle")
                    }
                    .accessibilityLabel("Retirer \(artist.artistName)")
                }

                ForEach(results.filter { result in !artists.contains { $0.id == result.id } }) { artist in
                    Button {
                        artists.append(artist)
                        query = ""
                    } label: {
                        Label(artist.artistName, systemImage: "plus.circle")
                    }
                }

                if isSearching {
                    ProgressView("Recherche…")
                } else if let searchError {
                    Text(searchError).foregroundStyle(.secondary)
                }
            }

            Section {
                ButtonPurple(title: "Enregistrer mon profil", isSelected: false, action: saveProfile)
                    .disabled(firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoadingPhoto)
            }
        }
        .tint(.purpleChord)
        .navigationTitle("Créer mon profil")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Annuler") { dismiss() }
            }
        }
        .onAppear(perform: loadProfile)
        .task(id: query) { await searchArtists(for: query) }
        .task(id: photo) { await loadPhoto(photo) }
        .alert("Le profil n’a pas pu être enregistré.", isPresented: $saveError) {
            Button("OK", role: .cancel) {}
        }
    }

    private func loadProfile() {
        firstName = savedFirstName
        lastName = savedLastName
        avatar = savedAvatar
        if let savedArtists {
            artists = (try? JSONDecoder().decode([ITunesArtist].self, from: savedArtists)) ?? []
        }
        if let savedGenres {
            genres = (try? JSONDecoder().decode(Set<Genres>.self, from: savedGenres)) ?? []
        }
    }

    private func saveProfile() {
        let trimmedName = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, !isLoadingPhoto else { return }
        do {
            let artistData = try JSONEncoder().encode(artists)
            let genreData = try JSONEncoder().encode(genres)
            savedFirstName = trimmedName
            savedLastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
            savedAvatar = avatar
            savedArtists = artistData
            savedGenres = genreData
            onSave()
        } catch {
            saveError = true
        }
    }

    private func searchArtists(for input: String) async {
        results = []
        searchError = nil
        let term = input.trimmingCharacters(in: .whitespacesAndNewlines)
        isSearching = term.count >= 2
        guard isSearching else { return }

        defer {
            if !Task.isCancelled { isSearching = false }
        }
        do {
            try await Task.sleep(for: .milliseconds(300))
            let matches = try await service.searchArtists(term)
            try Task.checkCancellation()
            var seenIDs: Set<Int> = []
            results = matches.filter { seenIDs.insert($0.id).inserted }
            if results.isEmpty { searchError = "Aucun artiste trouvé." }
        } catch {
            if !Task.isCancelled { searchError = "Recherche indisponible. Réessaie dans un instant." }
        }
    }

    private func loadPhoto(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        isLoadingPhoto = true
        photoError = nil
        defer {
            if !Task.isCancelled { isLoadingPhoto = false }
        }
        do {
            let data = try await item.loadTransferable(type: Data.self)
            try Task.checkCancellation()
            if let data, let image = UIImage(data: data), let jpeg = image.jpegData(compressionQuality: 0.75) {
                avatar = jpeg
            } else {
                photoError = "Cette photo n’a pas pu être ouverte."
            }
        } catch {
            if !Task.isCancelled { photoError = "Cette photo n’a pas pu être ouverte." }
        }
    }
}

#Preview("Création du profil") {
    NavigationStack {
        RaChordProfileForm(onSave: {})
    }
}
