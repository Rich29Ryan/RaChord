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
    
    func AddSongToHistory(songName: String, songCoverUrl: URL, songArtist: String, songAlbum : String, songId: Int, songPreview: URL?) {
        songChooseNow.append(ITunesSong(trackId: songId, trackName: songName, artistName: songArtist, collectionName: songAlbum, artworkUrl100: songCoverUrl, previewUrl: songPreview))
    }
    func DeletesSongToHistory(songId: Int) {
        songChooseNow.removeAll { song in
            song.trackId == songId
        }
    }
}

