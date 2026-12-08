//
//  PreferenceStore.swift
//  RaChord
//
//  Created by apprenant05 on 07/12/2026.
//

import SwiftUI
import Combine


// MARK : Preference Storage
@MainActor
final class PreferencesStore: ObservableObject {

    @AppStorage("userPreferences")
    private var savedPreferences: Data = Data()

    @Published var preferences: Preferences?

    init() {
        load()
    }

    func load() {
        preferences = try? JSONDecoder().decode(
            Preferences.self,
            from: savedPreferences
        )
    }

    func save(_ newPreferences: Preferences) {
        guard let data = try? JSONEncoder().encode(newPreferences) else {
            return
        }

        savedPreferences = data
        preferences = newPreferences
    }
}
