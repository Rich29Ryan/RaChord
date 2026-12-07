//
//  AudioPreview.swift
//  RaChord
//

import SwiftUI

// MARK: - Slider

struct AudioPreview: View {
    @Bindable var audioVM: AudioPreviewModel

    private var canScrub: Bool {
        let hasPreview = audioVM.currentSong?.previewUrl != nil
        return hasPreview || audioVM.durationSeconds > 0
    }

    var body: some View {
        HStack(spacing: 8) {
            Text(audioVM.formatTime(audioVM.playedSeconds))
                .monospacedDigit()

            Slider(
                value: $audioVM.playedSeconds,
                in: 0...max(audioVM.durationSeconds, 0.1),
                onEditingChanged: { editing in
                    audioVM.isSeeking = editing
                    if !editing {
                        audioVM.seek(to: audioVM.playedSeconds)
                    }
                }
            )
            .tint(.purpleChord)
            .disabled(!canScrub)

            Text(audioVM.formatTime(audioVM.durationSeconds))
                .monospacedDigit()
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }
}

// MARK: - Bouton Play

struct AudioPreviewPlayButton: View {
    let music: Music
    @Bindable var audioVM: AudioPreviewModel
    var size: CGFloat = 56
    var tint: Color = .purpleChord

    private var targetSong: ITunesSong {
        let converted = music.toITunesSong()
        if let current = audioVM.currentSong,
           current.trackName.caseInsensitiveCompare(converted.trackName) == .orderedSame,
           current.artistName.caseInsensitiveCompare(converted.artistName) == .orderedSame {
            return current
        }
        return converted
    }

    private var isCurrentPlaying: Bool {
        audioVM.isPlaying && audioVM.isSongPlaying(targetSong)
    }

    var body: some View {
        Button {
            Task {
                if targetSong.previewUrl == nil {
                    await audioVM.loadFreshPreview(for: targetSong, autoPlay: true)
                } else {
                    audioVM.togglePlay(for: targetSong)
                }
            }
        } label: {
            if audioVM.isLoading && audioVM.isSongPlaying(targetSong) {
                ProgressView()
                    .tint(tint)
                    .frame(width: size, height: size)
            } else {
                Image(systemName: isCurrentPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: size))
                    .foregroundStyle(tint)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    @Previewable @State var audioVM = AudioPreviewModel()

    let sampleMusic = Music(
        titre: "Blinding Lights",
        artist: [Artist(nameArist: "The Weeknd", photoArtist: "")],
        album: "After Hours",
        genre: [.pop],
        mood: [],
        moment: [],
        energie: [],
        image: ""
    )

    VStack(spacing: 16) {
        if let song = audioVM.currentSong {
            VStack(spacing: 4) {
                Text(song.trackName)
                    .font(.headline)
                Text(song.artistName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        } else if audioVM.isLoading {
            ProgressView("Récupération de l'extrait...")
        }

        AudioPreview(audioVM: audioVM)

        AudioPreviewPlayButton(
            music: audioVM.currentSong?.toMusic() ?? sampleMusic,
            audioVM: audioVM
        )
    }
    .padding()
    .task {
        await audioVM.loadFreshPreview(for: sampleMusic.toITunesSong(), autoPlay: false)
    }
}
