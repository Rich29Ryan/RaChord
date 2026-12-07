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

enum SwipeAction {
    case delete
    case next
    case none
}

@Observable
@MainActor
final class RecommendationsViewModel {

    // MARK: - Données personnalisées

    var currentMusic: Music
    var selectedMusic1: Music
    var selectedMusic2: Music
    var selectedMusic3: Music
    var receivedSelections: [Music]

    var currentIndex = 0
    var isFinished = false
    var deletedMusicIDs: Set<PersistentIdentifier> = []
    private var hasCustomRecommendations = false

    private var trackIDsByMusicID: [PersistentIdentifier: Int] = [:]
    private var previewURLsByMusicID: [PersistentIdentifier: URL] = [:]

    var currentTrackId: Int? {
        trackIDsByMusicID[currentMusic.id]
    }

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

    // MARK: - Variables à ne pas modifier

    var people = "Jeanne"
    var commentText = "Ma découverte de la semaine!!!"
    var comJeanne1 = "Ma découverte de la semaine!!!"
    var comJeanne2 = "Super morceau 🎶"
    var comJeanne3 = "Ca donne des good vibes 😃"

    var isCommentSelected = false
    var newCommentDraft = ""
    var sentText = ""

    var isPlaying = false
    var isSeeking = false

    // en secondes
    var playedTrack: Double = 0
    var startTrack: Double = 0
    var endTrack: Double = 30

    @ObservationIgnored private var player: AVPlayer?
    @ObservationIgnored private var timeObserverToken: Any?
    @ObservationIgnored private var endObserverToken: Any?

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

    // MARK: - Audio (lié à currentMusic + iTunes)

    func trackId(for music: Music) -> Int? {
        trackIDsByMusicID[music.id]
    }

    func registerITunesMetadata(for music: Music, trackId: Int?, previewUrl: URL?) {
        if let trackId {
            trackIDsByMusicID[music.id] = trackId
        }
        if let previewUrl {
            previewURLsByMusicID[music.id] = previewUrl
        }
    }

    func loadPreviewForCurrentMusic(autoPlay: Bool = false) {
        clearPlayerObservers()
        player?.pause()
        player = nil
        playedTrack = startTrack
        endTrack = 30

        guard let url = previewURLsByMusicID[currentMusic.id] else {
            isPlaying = false
            return
        }

        configurePlayer(with: url, autoPlay: autoPlay)
    }

    private func configurePlayer(with url: URL, autoPlay: Bool = false) {
        clearPlayerObservers()

        let item = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: item)
        player = newPlayer

        let interval = CMTime(seconds: 0.25, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserverToken = newPlayer.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            let currentSeconds = CMTimeGetSeconds(time)
            MainActor.assumeIsolated {
                guard let self, !self.isSeeking else { return }
                if currentSeconds.isFinite && currentSeconds >= 0 {
                    self.playedTrack = min(currentSeconds, self.endTrack)
                }
                if let duration = newPlayer.currentItem?.duration.seconds, duration.isFinite && duration > 0 {
                    self.endTrack = duration
                }
            }
        }

        endObserverToken = NotificationCenter.default.addObserver(
            forName: AVPlayerItem.didPlayToEndTimeNotification,
            object: item,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.isPlaying = false
                self.playedTrack = self.startTrack
                self.player?.seek(to: .zero)
            }
        }

        if autoPlay {
            newPlayer.play()
            isPlaying = true
        } else {
            isPlaying = false
        }
    }

    private func clearPlayerObservers() {
        if let token = timeObserverToken, let activePlayer = player {
            activePlayer.removeTimeObserver(token)
            timeObserverToken = nil
        }
        if let token = endObserverToken {
            NotificationCenter.default.removeObserver(token)
            endObserverToken = nil
        }
    }

    func seekPreview(to seconds: Double) {
        let clamped = max(startTrack, min(seconds, endTrack))
        playedTrack = clamped
        let targetTime = CMTime(seconds: clamped, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        player?.seek(to: targetTime)
    }

    func togglePreviewPlayback() {
        if player == nil {
            guard let url = previewURLsByMusicID[currentMusic.id] else { return }
            configurePlayer(with: url, autoPlay: true)
            return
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

    func pausePreview() {
        player?.pause()
        isPlaying = false
    }

    func stopAndClearPlayer() {
        clearPlayerObservers()
        player?.pause()
        player = nil
        isPlaying = false
        playedTrack = startTrack
    }

    // MARK: - Navigation & Swipe

    func resolveSwipeAction(translationWidth: CGFloat, threshold: CGFloat = 100) -> SwipeAction {
        if translationWidth < -threshold {
            return .delete
        } else if translationWidth > threshold {
            return .next
        } else {
            return .none
        }
    }

    func performSwipeAction(_ action: SwipeAction) {
        switch action {
        case .delete:
            removeCurrentMusic()
        case .next:
            advanceMusic()
        case .none:
            break
        }
    }

    func applyDefaultRecommendationsIfNeeded() {
        guard !hasCustomRecommendations else { return }
        applyRecommendations(
            Self.defaultMusics(),
            trackIDsByMusicID: [:],
            previewURLsByMusicID: [:],
            markAsCustom: false
        )
    }

    func applyRecommendations(
        _ musics: [Music],
        trackIDsByMusicID: [PersistentIdentifier: Int] = [:],
        previewURLsByMusicID: [PersistentIdentifier: URL] = [:],
        peopleName: String? = nil,
        markAsCustom: Bool = true
    ) {
        guard !musics.isEmpty else { return }

        if markAsCustom {
            hasCustomRecommendations = true
        }

        if let peopleName, !peopleName.isEmpty {
            people = peopleName
        }

        self.trackIDsByMusicID = trackIDsByMusicID
        self.previewURLsByMusicID = previewURLsByMusicID

        let fallback = musics.first!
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
        let shouldAutoPlay = isPlaying

        var idx = max(0, startIndex)
        while idx < receivedSelections.count {
            let candidate = receivedSelections[idx]
            if !deletedMusicIDs.contains(candidate.id) {
                currentIndex = idx
                currentMusic = candidate
                loadPreviewForCurrentMusic(autoPlay: shouldAutoPlay)
                return
            }
            idx += 1
        }

        stopAndClearPlayer()
        currentIndex = receivedSelections.count
        isFinished = true
    }

    // MARK: - Commentaire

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

    // MARK: - Favoris

    func isMusicFavorite(_ track: Music, in libraries: [LibraryModel]) -> Bool {
        libraries.containsFavoriteMusic(track)
    }

    func favoriteTracks(from libraries: [LibraryModel]) -> [Music] {
        libraries.favoriteEntries.flatMap(\.music)
    }

    func toggleFavorite(
        _ track: Music? = nil,
        trackId: Int? = nil,
        in libraries: inout [LibraryModel],
        context: ModelContext
    ) {
        let target = track ?? currentMusic
        let resolvedTrackId = trackId ?? trackIDsByMusicID[target.id]
        libraries.toggleFavorite(target, trackId: resolvedTrackId, context: context)
        try? context.save()
    }

    func comeBackLater() {
        pausePreview()
    }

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
                image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQZaNVXxAIYGMfsJqr4Jf2bz5WZygK1KGdHBMe1zjntOA&s=10"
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
