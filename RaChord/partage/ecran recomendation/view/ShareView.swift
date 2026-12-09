//
//  ShareView.swift
//  RaChord
//
//  Created by Apprenant 106 on 30/11/2026.
//

import SwiftUI
import SwiftData

struct ShareView: View {
    var onFinish: () -> Void
    
    @State private var showPartage = false
    

    var body: some View {
        VStack {
            Text("Choisis  et reçois tes reco du jour")
                .font(.title2)
                .fontWeight(.bold)
                .padding()

            Button {
                showPartage = true
            } label: {
                Text("C'est parti")
                    .foregroundStyle(.white)
                    .padding()
                    .background(.purpleChord, in: RoundedRectangle(cornerRadius: 100))
            }

            Button("Plus tard", action: onFinish)
                .foregroundStyle(.purpleChord)
                .underline()
        }
        .navigationDestination(isPresented: $showPartage) {
            PartageView()
        }
    } // Body
} // Struct

#Preview {
    NavigationStack {
        ShareView(onFinish: {})
    }
    .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
    .environment(PreferencesStore())
    .environment(AppSession())
    .environment(RecommendationsViewModel())
    
}
