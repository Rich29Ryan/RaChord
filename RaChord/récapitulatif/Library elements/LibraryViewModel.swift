//
//  LibraryViewModel.swift
//  RaChord
//
//  Created by Apprenant 99 on 30/11/2026.
//

import Foundation
import SwiftData

struct LibraryViewModel {
    struct DisplayedLibraryItem: Identifiable {
        struct ID: Hashable {
            let entryID: PersistentIdentifier
            let position: Int
        }

        let id: ID
        let libraryInfo: LibraryModel
        let music: Music
        let songDetails: ITunesSong
    }

    func groupedItems(
        from libraries: [LibraryModel],
        for filter: Int
    ) -> [Date: [DisplayedLibraryItem]] {
        let category: Category?
        switch filter {
        case 2: category = .received
        case 3: category = .shared
        case 4: category = .favorite
        default: category = nil
        }

        let entries = category.map { category in
            libraries.filter { $0.hasCategory(category) }
        } ?? libraries

        let items = entries.flatMap { entry in
            entry.music.enumerated().map { position, music in
                DisplayedLibraryItem(
                    id: .init(entryID: entry.persistentModelID, position: position),
                    libraryInfo: entry,
                    music: music,
                    songDetails: music.toITunesSong(
                        trackId: entry.trackId,
                        previewUrl: music.previewUrl.flatMap { URL(string: $0) }
                    )
                )
            }
        }

        let calendar = Calendar.current
        return Dictionary(grouping: items) { item in
            let date = Date(timeIntervalSince1970: TimeInterval(item.libraryInfo.addedDate))
            return calendar.startOfDay(for: date)
        }
    }
}
