//
//  AudioPreviewTestView.swift
//  RaChord
//
//  Created by apprenant05 on 04/12/2026.
//

import AVFoundation
import SwiftData
import SwiftUI

private struct iTunesSearchResponse: Decodable {
    let results: [iTunesSong]
}

private struct iTunesSong: Decodable {
    let trackName: String
    let artistName: String
    let artworkUrl100: String?
    let previewUrl: String?
    let trackViewUrl: String?
}

struct AudioPreviewTestView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \AudioPreviewModel.updatedAt, order: .reverse) private var savedPreviews: [AudioPreviewModel]

    @State private var currentPreview: AudioPreviewModel?
    @State private var player: AVPlayer?
    @State private var timeObserver: Any?
    @State private var endObserver: Any?

    @State private var isPlaying = false
    @State private var isLoadingTrack = false
    @State private var isDraggingSlider = false
    @State private var playedSeconds: Double = 0
    @State private var durationSeconds: Double = 30
    @State private var statusMessage: String?

    private let randomSearchTerms = [
        "Daft Punk",
        "Drake",
        "The Weeknd",
        "Dua Lipa",
        "Coldplay",
        "Justice",
        "Phoenix",
        "Tame Impala"
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if isLoadingTrack {
                    ProgressView("Recherche d'un extrait iTunes...")
                        .frame(maxHeight: .infinity)
                } else if let track = currentPreview {
                    trackCard(track)
                    playbackControls(for: track)
                } else {
                    ContentUnavailableView(
                        "Aucun extrait chargé",
                        systemImage: "waveform",
                        description: Text("Tire un morceau au hasard sur iTunes pour tester le son.")
                    )
                }

                if let statusMessage {
                    Text(statusMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                Button {
                    Task { await fetchRandomiTunesTrack() }
                } label: {
                    Label("Nouvelle musique au hasard (iTunes)", systemImage: "shuffle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.purpleChord)
                .disabled(isLoadingTrack)
            }
            .padding()
            .navigationTitle("Test Son iTunes")
            .task {
                if currentPreview == nil {
                    if let existing = savedPreviews.first, existing.previewURL != nil {
                        attachModel(existing, autoLoadPlayer: true)
                    } else {
                        await fetchRandomiTunesTrack()
                    }
                }
            }
            .onDisappear {
                cleanupPlayer()
            }
        }
    }

    private func trackCard(_ track: AudioPreviewModel) -> some View {
        VStack(spacing: 12) {
            if let artworkURL = track.artworkURL {
                AsyncImage(url: artworkURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure, .empty:
                        Color.secondary.opacity(0.2)
                            .overlay {
                                Image(systemName: "music.note")
                                    .font(.largeTitle)
                                    .foregroundStyle(.secondary)
                            }
                    @unknown default:
                        Color.secondary.opacity(0.2)
                    }
                }
                .frame(width: 240, height: 240)
                .clipped()
            }

            VStack(spacing: 4) {
                Text(track.trackName)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                Text(track.artistName)
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func playbackControls(for track: AudioPreviewModel) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Text(formatTime(playedSeconds))
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)

                Slider(
                    value: $playedSeconds,
                    in: 0...max(durationSeconds, 0.1),
                    onEditingChanged: { editing in
                        isDraggingSlider = editing
                        if !editing {
                            seek(to: playedSeconds)
                        }
                    }
                )
                .tint(.purpleChord)
                .disabled(track.previewURL == nil)

                Text(formatTime(durationSeconds))
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 16) {
                Button {
                    togglePlayback()
                } label: {
                    Label(
                        isPlaying ? "Pause" : "Écouter (30s)",
                        systemImage: isPlaying ? "pause.circle.fill" : "play.circle.fill"
                    )
                    .font(.headline)
                }
                .buttonStyle(.borderedProminent)
                .tint(.redChord)
                .disabled(track.previewURL == nil)

                if let viewURL = track.trackViewURL {
                    Link(destination: viewURL) {
                        Label("Apple Music", systemImage: "arrow.up.right.square")
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }

    private func fetchRandomiTunesTrack() async {
        isLoadingTrack = true
        statusMessage = nil
        cleanupPlayer()

        let term = randomSearchTerms.randomElement() ?? "Daft Punk"
        let encoded = term.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "pop"
        let urlString = "https://itunes.apple.com/search?term=\(encoded)&media=music&entity=song&limit=25"

        guard let url = URL(string: urlString) else {
            statusMessage = "URL de recherche invalide."
            isLoadingTrack = false
            return
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(iTunesSearchResponse.self, from: data)
            let playableSongs = decoded.results.filter { $0.previewUrl != nil }

            guard let picked = playableSongs.randomElement() else {
                statusMessage = "Aucun extrait audio trouvé pour « \(term) ». Réessayez."
                isLoadingTrack = false
                return
            }

            let model = AudioPreviewModel(
                trackName: picked.trackName,
                artistName: picked.artistName,
                artworkURLString: picked.artworkUrl100,
                previewURLString: picked.previewUrl,
                trackViewURLString: picked.trackViewUrl,
                playedSeconds: 0,
                durationSeconds: 30
            )
            modelContext.insert(model)
            try? modelContext.save()

            attachModel(model, autoLoadPlayer: true)
            statusMessage = "Morceau tiré depuis « \(term) » et enregistré dans SwiftData."
        } catch {
            statusMessage = "Erreur réseau iTunes : \(error.localizedDescription)"
        }

        isLoadingTrack = false
    }

    private func attachModel(_ model: AudioPreviewModel, autoLoadPlayer: Bool) {
        currentPreview = model
        playedSeconds = 0
        durationSeconds = max(model.durationSeconds, 0.1)
        isPlaying = false

        if autoLoadPlayer, let url = model.previewURL {
            configurePlayer(with: url, model: model)
        }
    }

    private func configurePlayer(with url: URL, model: AudioPreviewModel) {
        cleanupPlayer()

        let item = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: item)
        self.player = newPlayer

        Task { @MainActor in
            if let loadedDuration = try? await item.asset.load(.duration) {
                let seconds = CMTimeGetSeconds(loadedDuration)
                if seconds.isFinite && seconds > 0 {
                    self.durationSeconds = seconds
                    model.durationSeconds = seconds
                }
            }
        }

        let interval = CMTime(seconds: 0.1, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserver = newPlayer.addPeriodicTimeObserver(forInterval: interval, queue: .main) { time in
            let current = CMTimeGetSeconds(time)
            guard current.isFinite && current >= 0 else { return }

            Task { @MainActor in
                guard !self.isDraggingSlider else { return }
                let clamped = min(current, self.durationSeconds)
                self.playedSeconds = clamped
                model.playedSeconds = clamped
            }
        }

        endObserver = NotificationCenter.default.addObserver(
            forName: AVPlayerItem.didPlayToEndTimeNotification,
            object: item,
            queue: .main
        ) { _ in
            Task { @MainActor in
                self.isPlaying = false
                self.playedSeconds = 0
                model.playedSeconds = 0
                self.player?.seek(to: .zero)
            }
        }
    }

    private func togglePlayback() {
        guard let player else {
            if let url = currentPreview?.previewURL, let model = currentPreview {
                configurePlayer(with: url, model: model)
                self.player?.play()
                isPlaying = true
            }
            return
        }

        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
    }

    private func seek(to seconds: Double) {
        guard let player else { return }
        let clamped = min(max(seconds, 0), durationSeconds)
        playedSeconds = clamped
        currentPreview?.playedSeconds = clamped
        let target = CMTime(seconds: clamped, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        player.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero)
    }

    private func cleanupPlayer() {
        player?.pause()
        if let timeObserver, let player {
            player.removeTimeObserver(timeObserver)
        }
        timeObserver = nil

        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
        }
        endObserver = nil
        player = nil
        isPlaying = false
    }

    private func formatTime(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

#Preview {
    AudioPreviewTestView()
        .modelContainer(for: [AudioPreviewModel.self], inMemory: true)
}
