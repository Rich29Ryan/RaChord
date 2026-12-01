//
//  cloView.swift
//  RaChord
//
//  Created by claudine COR on 30/11/2026.
//

import SwiftUI

// bouton violet "Recevoir 3 reco!" et "Enregistrer mes modifications" .

struct PrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(Capsule().fill(Color.purpleChord))
        }
    }
}

// Etiquettes de genres musicaux
import SwiftUI

struct GenreCase: View {
    @Binding var selection: Set<Genres>
    @State private var showAll = false

// on met seulement 5 genres visibles (Figma)
    
    private let principaux: [Genres] = [.soul, .pop, .electro, .rock, .jazz]

    private var affiches: [Genres] {
        if showAll {
            return Genres.allCases
        }
        let autresChoisis = Genres.allCases.filter {
            selection.contains($0) && !principaux.contains($0)
        }
        return principaux + autresChoisis
    }

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 8)],
                  alignment: .leading, spacing: 8) {

            ForEach(affiches, id: \.self) { genre in
                let isOn = selection.contains(genre)

                Text(genre.rawValue)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .foregroundStyle(isOn ? .white : Color.purpleChord)
                    .background(Capsule().fill(isOn ? Color.yellowChord : Color(.systemGray5)))
                    .onTapGesture {
                        withAnimation(.snappy(duration: 0.2)) {
                            if isOn { selection.remove(genre) } else { selection.insert(genre) }
                        }
                    }
            }

            
            Image(systemName: showAll ? "minus" : "plus")
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .foregroundStyle(Color.purpleChord)
                .background(Capsule().fill(Color(.systemGray5)))
                .onTapGesture {
                    withAnimation(.snappy(duration: 0.25)) { showAll.toggle() }
                }
        }
    }
}
/* si l'utilisateur désélectionne un genre « secondaire » (par exemple Rap) pendant que la liste est refermée, il disparaît aussitôt de l'affichage. C'est cohérent avec la règle choisie, et l'animation .snappy rend la disparition fluide.
 */
