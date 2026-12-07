//
//  AudioPreviewModel.swift
//  RaChord
//
//  Created by apprenant05 on 04/12/2026.
//

import AVFoundation
import Foundation
import Observation
import SwiftData

@Observable
@MainActor
final class AudioPreviewModel {
    var currentSong: ITunesSong?
    var isPlaying: Bool = false
    var playedSeconds: Double = 0
    var durationSeconds: Double = 30
    var isSeeking: Bool = false
    var isLoading: Bool = false
    var errorMessage: String?

    private var player: AVPlayer?
    private var timeObserver: Any?
    private var endObserver: Any?

    // MARK: - API iTunes

    func searchSongs(term: String, limit: Int = 10) async -> [ITunesSong] {
        guard let encoded = term.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://itunes.apple.com/search?term=\(encoded)&media=music&entity=song&limit=\(limit)") else {
            errorMessage = "URL de recherche invalide."
            return []
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(ITunesResponse.self, from: data)
            return response.results
        } catch {
            errorMessage = "Erreur iTunes : \(error.localizedDescription)"
            return []
        }
    }

    // MARK: - Contrôle de lecture par morceau

    /// Lance ou met en pause l'extrait d'un `ITunesSong` précis.
    /// Si un autre morceau jouait, il est remplacé proprement.
    func togglePlay(for song: ITunesSong) {
        if currentSong?.id == song.id {
            if isPlaying {
                pause()
            } else {
                play()
            }
        } else {
            load(song: song, autoPlay: true)
        }
    }

    func isSongPlaying(_ song: ITunesSong) -> Bool {
        currentSong?.id == song.id && isPlaying
    }

    func load(song: ITunesSong, autoPlay: Bool = false) {
        stopAndClear()
        currentSong = song
        playedSeconds = 0
        durationSeconds = 30

        guard let previewURL = song.previewUrl else {
            errorMessage = "Aucun extrait disponible pour ce morceau."
            return
        }

        let item = AVPlayerItem(url: previewURL)
        let newPlayer = AVPlayer(playerItem: item)
        self.player = newPlayer

        // Récupère la durée réelle (~30s) dès qu'elle est disponible
        Task { @MainActor [weak self] in
            guard let self else { return }
            if let duration = try? await item.asset.load(.duration) {
                let seconds = CMTimeGetSeconds(duration)
                if seconds.isFinite && seconds > 0 {
                    self.durationSeconds = seconds
                }
            }
        }

        // Met à jour la position de lecture pour le Slider
        let interval = CMTime(seconds: 0.1, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserver = newPlayer.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            let current = CMTimeGetSeconds(time)
            guard current.isFinite && current >= 0 else { return }

            Task { @MainActor [weak self] in
                guard let self, !self.isSeeking else { return }
                self.playedSeconds = min(current, self.durationSeconds)
            }
        }

        // Remet à zéro à la fin de l'extrait
        endObserver = NotificationCenter.default.addObserver(
            forName: AVPlayerItem.didPlayToEndTimeNotification,
            object: item,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isPlaying = false
                self.playedSeconds = 0
                self.player?.seek(to: .zero)
            }
        }

        if autoPlay {
            play()
        }
    }

    func play() {
        guard let player else { return }
        player.play()
        isPlaying = true
    }

    func pause() {
        player?.pause()
        isPlaying = false
    }

    func seek(to seconds: Double) {
        guard let player else { return }
        let clamped = min(max(seconds, 0), durationSeconds)
        playedSeconds = clamped
        let target = CMTime(seconds: clamped, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        player.seek(to: target, toleranceBefore: .zero, toleranceAfter: .zero)
    }

    func stopAndClear() {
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

    func formatTime(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

extension AudioPreviewModel {
    /// Interroge l'API iTunes à la volée pour récupérer un `previewUrl` frais
    /// correspondant au morceau donné, puis le charge dans le lecteur.
    func loadFreshPreview(for song: ITunesSong, autoPlay: Bool = false) async {
        let query = "\(song.trackName) \(song.artistName)"
        let results = await searchSongs(term: query, limit: 5)

        let matchedSong = results.first(where: { $0.id == song.id && $0.previewUrl != nil })
            ?? results.first(where: { $0.previewUrl != nil })
            ?? song

        load(song: matchedSong, autoPlay: autoPlay)
    }
}
