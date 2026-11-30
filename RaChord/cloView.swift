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

// Etiquettes de genres musicaux...contient encore des erreurs

import SwiftUI

struct GenreCase: View {
    @Binding var selection: Set<Genres>
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 90), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(Genres.allCases, id: \.self) { genre in
                let isOn = selection.contains(genre)
                
                Text(genre.rawValue)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .foregroundStyle(isOn ? .white : Color.rcViolet)
                    .background(Capsule().fill(isOn ? Color.rcJaune : Color(.systemGray5)))
                    .onTapGesture {
                        withAnimation(.snappy(duration: 0.2)) {
                            if isOn { selection.remove(genre) } else { selection.insert(genre) }
                        }
                    }
            }
        }
    }
}

