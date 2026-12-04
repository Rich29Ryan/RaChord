//
//  RootView.swift
//  RaChord
//
//  Created by apprenant05 on 02/12/2026.
//

import SwiftUI
import SwiftData

struct RootView: View {
    @State var recommendationsVM = RecommendationsViewModel()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ContentView()
            .environment(recommendationsVM)
            .modelContainer(for: [LibraryModel.self, AudioPreviewModel.self], inMemory: true)
            .onAppear {
                // Optionnel : seed initial si la base est vide
            }
    }
}


