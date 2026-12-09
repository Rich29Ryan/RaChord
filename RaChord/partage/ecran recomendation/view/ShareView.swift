//
//  shareView.swift
//  RaChord
//
//  Created by Apprenant 106 on 30/11/2026.
//

import SwiftUI
import SwiftData

struct ShareView: View {
    @Environment(AppSession.self) private var session

    var body: some View {
        VStack(spacing: 16) {
            Text("Choisis et reçois tes reco du jour")
                .font(.title2.bold())
                .multilineTextAlignment(.center)

            NavigationLink {
                AddShare()
            } label: {
                Text("C'est parti")
                    .foregroundStyle(.white)
                    .padding()
                    .background(.purpleChord, in: .capsule)
            }

            Button("Plus tard") {
                withAnimation {
                    session.showsDailyShare = false
                    session.selectedTab = .bibliotheque
                }
            }
            .foregroundStyle(.purpleChord)
            .underline()
        }
        .padding()
    }
}

#Preview {
    NavigationStack {
        ShareView()
    }
    .environment(AppSession())
    .environment(RecommendationsViewModel())
    .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
}
