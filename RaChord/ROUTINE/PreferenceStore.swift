//
//  PreferenceStore.swift
//  RaChord
//
//  Created by apprenant05 on 07/12/2026.
//

import SwiftUI
import Combine


// MARK : Preference Storage
import SwiftUI
import Observation

import SwiftUI
import Observation

@MainActor
@Observable
final class PreferencesStore {

    private let storageKey = "userPreferences"

    var preferences: Preferences?

    init() {
        load()
    }

    // MARK: - Load

    func load() {
        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ) else {
            preferences = nil
            return
        }

        preferences = try? JSONDecoder().decode(
            Preferences.self,
            from: data
        )
    }

    // MARK: - Save

    func save(_ newPreferences: Preferences) {

        guard let data = try? JSONEncoder().encode(
            newPreferences
        ) else {
            return
        }

        UserDefaults.standard.set(data, forKey: storageKey)

        preferences = newPreferences
    }
}

    
    
    
