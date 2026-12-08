//
//  shareView.swift
//  RaChord
//
//  Created by Apprenant 106 on 30/11/2026.
//

import SwiftUI
import SwiftData

struct shareView: View {
    var onFinish: () -> Void

    var body: some View {
        NavigationStack {
            VStack {
                Text("Choisis  et reçois tes reco du jour")
                    .font(.title2)
                    .fontWeight(.bold)
                NavigationLink {
                    AddShare(onFinish: onFinish)
                } label: {
                    Text("C'est parti")
                        .foregroundStyle(.white)
                        .padding()
                        .background(.purpleChord, in: RoundedRectangle(cornerRadius: 100))
                    
                    
                }
                .padding()
                
                NavigationLink {
                    LibraryView()
                } label: {
                    Text("Plus tard")
                        .foregroundStyle(.purpleChord)
                        .underline()
                }
                
            
            }
        }
    }
}

#Preview {
    shareView(onFinish: {})
        .modelContainer(for: [Music.self, Artist.self, SongComment.self], inMemory: true)
}
