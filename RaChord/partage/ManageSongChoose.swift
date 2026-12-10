//
//  ManageSongChoose.swift
//  RaChord
//
//  Created by Apprenant 106 on 03/12/2026.
//


//
//  selectSong.swift
//  RaChord
//
//  Created by Apprenant 106 on 03/12/2026.
//
import Foundation
import SwiftData
import SwiftUI

@Observable
class ManageSongChoose {
    var songchoose: [ITunesSong] = []
    var songChooseNow: [ITunesSong] = []
    private var savedTrackIDs: Set<Int> = []

    private let songsKey = "dailySelectedSongs"
    private let dateKey = "dailySelectedSongsDate"

    init() {
        restore()
    }

    @MainActor
    func saveShare(in context: ModelContext) throws {
        let trackIDs = Set(songChooseNow.map(\.trackId))
        if trackIDs != savedTrackIDs {
            var addedTrackIDs: Set<Int> = []
            let tracks = songChooseNow
                .filter { addedTrackIDs.insert($0.trackId).inserted }
                .map { song in
                    let music = song.toMusic()
                    music.previewUrl = song.previewUrl?.absoluteString
                    return music
                }

            var libraries: [LibraryModel] = []
            libraries.add(tracks, to: .shared, context: context)
        }

        try context.save()
        savedTrackIDs = trackIDs
    }

    func AddSongToHistory(songName: String, songCoverUrl: URL?, songArtist: String, songAlbum: String, songId: Int, songPreview: URL?) {
        guard songChooseNow.count < 3, !songChooseNow.contains(where: { $0.trackId == songId }) else { return }
        songChooseNow.append(ITunesSong(trackId: songId, trackName: songName, artistName: songArtist, collectionName: songAlbum, artworkUrl100: songCoverUrl, previewUrl: songPreview))
        persist()
    }

    func DeletesSongToHistory(songId: Int) {
        songChooseNow.removeAll { $0.trackId == songId }
        persist()
    }

    // MARK: - Persistance du jour

    func clear() {
        songChooseNow = []
        savedTrackIDs = []
        UserDefaults.standard.removeObject(forKey: songsKey)
        UserDefaults.standard.removeObject(forKey: dateKey)
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(songChooseNow) else { return }
        UserDefaults.standard.set(data, forKey: songsKey)
        UserDefaults.standard.set(Date(), forKey: dateKey)
    }

    private func restore() {
        guard let date = UserDefaults.standard.object(forKey: dateKey) as? Date,
              Calendar.current.isDateInToday(date),
              let data = UserDefaults.standard.data(forKey: songsKey),
              let songs = try? JSONDecoder().decode([ITunesSong].self, from: data) else {
            songChooseNow = []
            return
        }
        songChooseNow = songs
    }
}
