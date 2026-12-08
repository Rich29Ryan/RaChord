//
//  ContentView.swift
//  RaChord
//
//  Created by Apprenant 106 on 27/11/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(AppSession.self) private var session

    var body: some View {
        @Bindable var bindableSession = session

        TabBar()
            .safeAreaInset(edge: .top, alignment: .trailing) {
                resetShareButton
            }
            .fullScreenCover(isPresented: $bindableSession.showsDailyShare) {
                ShareView()
                    .onAppear(perform: session.markDailyShareAsShown)
            }
            .onAppear(perform: session.evaluateDailyShare)
    }

    private var resetShareButton: some View {
        Button(action: session.resetDailyShare) {
            Image(systemName: "arrow.counterclockwise")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .padding(.trailing, 8)
        .accessibilityLabel("Réinitialiser le partage quotidien")
    }
}

#Preview {
    ContentView()
        .environment(AppSession())
        .environment(RecommendationsViewModel())
        .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
}
