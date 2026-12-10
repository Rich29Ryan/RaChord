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
    
    func AddSongToHistory(songName: String, songCoverUrl: URL?, songArtist: String, songAlbum : String, songId: Int, songPreview: URL?) {
        guard songChooseNow.count < 3, !songChooseNow.contains(where: { $0.trackId == songId }) else { return }
        songChooseNow.append(ITunesSong(trackId: songId, trackName: songName, artistName: songArtist, collectionName: songAlbum, artworkUrl100: songCoverUrl, previewUrl: songPreview))
    }
    func DeletesSongToHistory(songId: Int) {
        songChooseNow.removeAll { song in
            song.trackId == songId
        }
    }
}

