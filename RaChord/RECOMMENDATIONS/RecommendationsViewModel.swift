//
//  RecommendationsViewModel.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import Foundation
import Observation
import SwiftData
import AVFoundation

@Observable
@MainActor
final class RecommendationsViewModel {
    // MARK: - État de sélection et navigation
    private var player: AVPlayer?
    private var timeObserverToken: Any?
    private var endObserverToken: Any?
    private var isSeeking = false
    
    var currentIndex = 0
    var isFinished = false
    
    var currentMusic: Music
    var selectedMusic1: Music
    var selectedMusic2: Music
    var selectedMusic3: Music
    var receivedSelections: [Music]
    var deletedMusicIDs: Set<PersistentIdentifier> = []
    
    private var hasCustomRecommendations = false
    
    var primaryArtistName: String {
        currentMusic.artist.first?.nameArist ?? ""
    }
    
    var currentComment: String {
        switch currentIndex {
        case 0: return comJeanne1
        case 1: return comJeanne2
        case 2: return comJeanne3
        default: return commentText
        }
    }
    
    // MARK: - Variables UI et Audio
    var isCommentSelected = false
    var newCommentDraft = ""
    var sentText = ""
    var isPlaying = false
    
    var playedTrack: Double = 0
    var startTrack: Double = 0
    var endTrack: Double = 0.1
    
    // MARK: - Variables personnalisées
    var people = "Jeanne"
    var commentText = "Ma découverte de la semaine!!!"
    var comJeanne1 = "Ma découverte de la semaine!!!"
    var comJeanne2 = "Super morceau 🎶"
    var comJeanne3 = "Ca donne des good vibes 😃"
    
    init(currentMusic: Music? = nil) {
        let defaults = Self.defaultMusics()
        let first = currentMusic ?? defaults[0]
        let second = defaults[1]
        let third = defaults[2]
        
        self.currentMusic = first
        self.selectedMusic1 = first
        self.selectedMusic2 = second
        self.selectedMusic3 = third
        self.receivedSelections = [first, second, third]
        loadPreviewForCurrentMusic()
    }
    
    // MARK: - Invariants
    func formatTime(_ seconds: Double) -> String {
        let totalSeconds = max(0, Int(seconds.rounded()))
        let minutes = totalSeconds / 60
        let remainingSeconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }
    
    // MARK: - Fonctions
    func applyDefaultRecommendationsIfNeeded() {
        guard !hasCustomRecommendations else { return }
        applyRecommendations(Self.defaultMusics(), markAsCustom: false)
    }
    
    func applyRecommendations(_ musics: [Music], peopleName: String? = nil, markAsCustom: Bool = true) {
        guard let fallback = musics.first else { return }
        if markAsCustom {
            hasCustomRecommendations = true
        }
        if let peopleName, !peopleName.isEmpty {
            people = peopleName
        }
        
        let first = musics[safe: 0] ?? fallback
        let second = musics[safe: 1] ?? fallback
        let third = musics[safe: 2] ?? fallback
        
        selectedMusic1 = first
        selectedMusic2 = second
        selectedMusic3 = third
        receivedSelections = [first, second, third]
        deletedMusicIDs.removeAll()
        
        currentIndex = 0
        isFinished = false
        currentMusic = first
        sentText = ""
        loadPreviewForCurrentMusic(autoPlay: false)
    }
    
    func advanceMusic() {
        moveToNextAvailableMusic(from: currentIndex + 1)
    }
    
    func removeCurrentMusic() {
        if receivedSelections.indices.contains(currentIndex) {
            deletedMusicIDs.insert(receivedSelections[currentIndex].id)
        }
        moveToNextAvailableMusic(from: currentIndex + 1)
    }
    
    private func moveToNextAvailableMusic(from startIndex: Int) {
        sentText = ""
        var idx = max(0, startIndex)
        while idx < receivedSelections.count {
            let candidate = receivedSelections[idx]
            if !deletedMusicIDs.contains(candidate.id) {
                currentIndex = idx
                currentMusic = candidate
                loadPreviewForCurrentMusic()
                return
            }
            idx += 1
        }
        stopAndClearPlayer()
        currentIndex = receivedSelections.count
        isFinished = true
    }
    
    // Commentaire
    func writeComment() {
        newCommentDraft = ""
        isCommentSelected.toggle()
    }
    
    func sendComment() {
        let trimmed = newCommentDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        sentText = trimmed
        newCommentDraft = ""
        isCommentSelected = false
    }
    
    // Favoris
    func isMusicFavorite(_ track: Music, in libraries: [LibraryModel]) -> Bool {
        libraries.containsFavoriteMusic(track)
    }
    
    func favoriteTracks(from libraries: [LibraryModel]) -> [Music] {
        libraries.favoriteEntries.flatMap(\.music)
    }
    
    func toggleFavorite(
        _ track: Music? = nil,
        in libraries: inout [LibraryModel],
        context: ModelContext
    ) {
        let target = track ?? currentMusic
        libraries.toggleFavorite(target, context: context)
        try? context.save()
    }
    
    // Play (extrait 30s)
    func loadPreviewForCurrentMusic() {
        stopAndClearPlayer()
        playedTrack = startTrack
        endTrack = 30
        isPlaying = false
        
        guard let previewString = currentMusic.previewUrl,
              let url = URL(string: previewString) else {
            endTrack = 0.1
            return
        }
        
        let playerItem = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: playerItem)
        self.player = newPlayer
        
        Task { @MainActor in
            if let duration = try? await playerItem.asset.load(.duration) {
                let seconds = CMTimeGetSeconds(duration)
                if seconds.isFinite && seconds > 0 {
                    self.endTrack = seconds
                }
            }
        }
        
        let interval = CMTime(seconds: 0.1, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserverToken = newPlayer.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            let currentSeconds = CMTimeGetSeconds(time)
            guard currentSeconds.isFinite && currentSeconds >= 0 else { return }
            Task { @MainActor [weak self] in
                guard let self, !self.isSeeking else { return }
                self.playedTrack = min(currentSeconds, self.endTrack)
            }
        }
        
        endObserverToken = NotificationCenter.default.addObserver(
            forName: AVPlayerItem.didPlayToEndTimeNotification,
            object: playerItem,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.isPlaying = false
                self.playedTrack = self.startTrack
                self.player?.seek(to: .zero)
            }
        }
    }
    
    func togglePreviewPlayback() {
        guard let previewString = currentMusic.previewUrl,
              URL(string: previewString) != nil else {
            print("⚠️ Aucune previewUrl valide pour \(currentMusic.titre)")
            return
        }
        
        // ⬇️ Lignes 236-237 corrigées ici
        Task.detached(priority: .userInitiated) {
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try? AVAudioSession.sharedInstance().setActive(true)
        }
        
        if player == nil {
            loadPreviewForCurrentMusic()
        }
        guard let player else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
    }

    func seekPreview(to seconds: Double) {
        guard let targetPlayer = player else { return }
        isSeeking = true
        let clamped = min(max(seconds, startTrack), endTrack)
        playedTrack = clamped
        let targetTime = CMTime(seconds: clamped, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        targetPlayer.seek(to: targetTime, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.isSeeking = false
            }
        }
    }
    
    func pausePreview() {
        player?.pause()
        isPlaying = false
    }
    
    func stopAndClearPlayer() {
        player?.pause()
        if let timeObserverToken, let player {
            player.removeTimeObserver(timeObserverToken)
        }
        timeObserverToken = nil
        if let endObserverToken {
            NotificationCenter.default.removeObserver(endObserverToken)
        }
        endObserverToken = nil
        player = nil
        isPlaying = false
    }
    
    // Autres
    func togglePlay() {
        isPlaying.toggle()
    }
    
    func comeBackLater() {}
    
    static func defaultMusics() -> [Music] {
        [
            Music(
                titre: "GOD'S PLAN",
                artist: [Artist(nameArist: "Drake", photoArtist: "")],
                album: "Scorpion",
                genre: [.rap],
                mood: [],
                moment: [],
                energie: [],
                image: "https://gstatic.com"
            ),
            Music(
                titre: "Blinding Lights",
                artist: [Artist(nameArist: "The Weeknd", photoArtist: "")],
                album: "After Hours",
                genre: [.pop],
                mood: [],
                moment: [],
                energie: [],
                image: ""
            ),
            Music(
                titre: "Levitating",
                artist: [Artist(nameArist: "Dua Lipa", photoArtist: "")],
                album: "Future Nostalgia",
                genre: [.pop],
                mood: [],
                moment: [],
                energie: [],
                image: ""
            )
        ]
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
