//
//  AddShareViewModel.swift
//  RaChord
//
//  Created by Apprenant 106 on 02/12/2026.
//


import Foundation
import Observation

@MainActor
@Observable
class AddShareViewModel {

    var itunesSongs: [ITunesSong] = []
    var isLoading = false
    var searchError: String?

    private let service = ITunesService()

    func searchITunes(_ text: String) async {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !query.isEmpty else {
            itunesSongs = []
            isLoading = false
            searchError = nil
            return
        }

        do {
            try await Task.sleep(for: .milliseconds(500))
            try Task.checkCancellation()

            isLoading = true
            searchError = nil

            let results = try await service.searchSongs(query)

            try Task.checkCancellation()

            itunesSongs = results
            isLoading = false

        } catch is CancellationError {
            // Nouvelle recherche
        } catch {
            if !Task.isCancelled {
                searchError = error.localizedDescription
                isLoading = false
            }
        }
    }
}