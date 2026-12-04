//
//  Swipecard.swift
//  RaChord
//
//  Created by apprenant05 on 04/12/2026.
//

import SwiftUI

struct Swipecard: View {
    let music: Music
    let artistName: String
    let isPlaying: Bool
    let isFavorite: Bool
    let onTogglePlay: () -> Void
    let onToggleFavorite: () -> Void

    var body: some View {
        ZStack {
            if let url = URL(string: music.image), !music.image.isEmpty {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure, .empty:
                        Color.gray.opacity(0.3)
                    @unknown default:
                        Color.gray.opacity(0.3)
                    }
                }
            } else {
                Color.gray.opacity(0.3)
            }

            LinearGradient(
                colors: [
                    .yellowChord.opacity(0.2),
                    .yellowChord.opacity(0.1),
                    .clear,
                    .yellowChord.opacity(0.1),
                    .yellowChord.opacity(0.2)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Button {
                onTogglePlay()
            } label: {
                Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .foregroundStyle(.purpleChord)
                    .font(.system(size: 110))
            }

            VStack {
                Spacer()
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(music.titre)
                            .font(.system(size: 28, weight: .semibold))
                        Text(artistName)
                    }
                    .padding()
                    .foregroundStyle(.white)

                    Spacer()

                    ButtonFavorite(
                        music: music,
                        isFavorite: isFavorite,
                        action: onToggleFavorite
                    )
                    .shadow(color: .black.opacity(0.5), radius: 5)
                    .padding()
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 400)
        .clipped()
    }
}
