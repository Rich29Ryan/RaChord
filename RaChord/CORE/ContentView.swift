//
//  ContentView.swift
//  RaChord
//
//  Created by Apprenant 106 on 27/11/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("lastDailyShareShownAt") private var lastShareShownAt = 0.0
    @State private var showsDailyShare = false

    var body: some View {
        Group {
            if showsDailyShare {
                shareView {
                    showsDailyShare = false
                }
                .onAppear {
                    lastShareShownAt = Date().timeIntervalSince1970
                }
            } else {
                LibraryView()
                    .safeAreaInset(edge: .bottom) {
                        Button {
                            lastShareShownAt = 0
                            showDailyShareIfNeeded()
                        } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .frame(width: 44, height: 44)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Réinitialiser le partage quotidien")
                    }

            }
        }
        .onAppear(perform: showDailyShareIfNeeded)
    }

    private func showDailyShareIfNeeded() {
        let lastShown = Date(timeIntervalSince1970: lastShareShownAt)
        if lastShareShownAt == 0 || !Calendar.current.isDateInToday(lastShown) {
            showsDailyShare = true
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Music.self, Artist.self, SongComment.self], inMemory: true)
}
