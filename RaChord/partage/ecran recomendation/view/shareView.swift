//
//  shareView.swift
//  RaChord
//
//  Created by Apprenant 106 on 30/11/2026.
//

import SwiftUI

struct shareView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Text("Choisis  et reçois tes reco du jour")
                    .font(.title2)
                    .fontWeight(.bold)
                NavigationLink {
                  AddShare()
                } label: {
                    Text("C'est parti")
                        .foregroundStyle(.white)
                        .padding()
                        .background(.purpleChord, in: RoundedRectangle(cornerRadius: 100))
                    
                    
                }
                .padding()
                
                NavigationLink{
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
    shareView()
}
