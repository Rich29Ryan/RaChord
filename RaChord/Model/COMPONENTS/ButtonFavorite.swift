//
//  ButtonFavorite.swift
//  RaChord
//
//  Created by apprenant05 on 01/12/2026.
//

import SwiftUI
import SwiftData


struct ButtonFavorite: View {
    @Environment(\.modelContext) private var modelContext
    
        var music: Music
        var isFavorite: Bool
        var action: () -> Void
    
    var body: some View {
        
        
        Button (action: action) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .foregroundStyle(.yellowChord)
                .font(.title)
            }
        .buttonStyle(.plain)
        
        
    }
}

#Preview {
    @Previewable @State var isFavorite = false
    
    let sampleMusic = Music(
        titre: "GOD'S PLAN",
        artist: [Artist(nameArist: "Drake", photoArtist: "")],
        album: "Scorpion",
        genre: [.rap],
        mood: [],
        moment: [],
        energie: [],
        image: ""
    )

    ButtonFavorite(
        music: sampleMusic,
        isFavorite: isFavorite,
        action: {
            isFavorite.toggle()
        }
    )
    .modelContainer(for: [Library.self], inMemory: true)
}
       
        
        
        // MARK : AJOUTER AUX FAVORIS
        
        extension Array where Element == Library {
            func containsMusic(_ track: Music) -> Bool {
                flatMap(\.music).contains { $0.id == track.id }
            }
            
            mutating func addFavorite(
                _ track: Music,
                context: ModelContext,
                addedDate: Int = Int(Date().timeIntervalSince1970),
                isFavorite: Bool = true
            ){
                
                // Si la musique est déjà dans les favoris
                if let entryIndex = firstIndex(where: { $0.contains(track) }) {
                    if isFavorite {
                        self[entryIndex].music.removeAll { $0.id == track.id }
                        if self[entryIndex].music.isEmpty {
                            let emptyEntry = remove(at: entryIndex)
                            context.delete(emptyEntry)
                        }
                    }
                    return
                }
                
                // // Sinon, on l'ajoute dans la dernière entrée ou on en crée une nouvelle
                if !isEmpty {
                    let lastIndex = count - 1
                    self[lastIndex].music.append(track)
                    self[lastIndex].addedDate = addedDate
                } else {
                    let newEntry = Library(
                        addedDate: addedDate,
                        category: [.favorite],
                        music: [track]
                    )
                    context.insert(newEntry)
                    append(newEntry)
                }
            }
        } // fin fonction
        
   

//Dans view MODEL
//var isCurrentMusicFavorite: Bool {
//        allFavoriteMusics.containsMusic(currentMusic)
//    }
//
//    var favoriteTracksList: [Music] {
//        allFavoriteMusics.musicLibrary
//    }
//
//    func addFavorite(_ track: Music? = nil) {
//        let target = track ?? currentMusic
//        allFavoriteMusics.addFavorite(target, toggleIfExists: true)
//    }



