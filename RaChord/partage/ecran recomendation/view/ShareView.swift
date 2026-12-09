//
//  ShareView.swift
//  RaChord
//
//  Created by Apprenant 106 on 30/11/2026.
//

import SwiftUI
import SwiftData

struct ShareView: View {
    @Environment(AppSession.self) private var session
    
    var onFinish: () -> Void
    
    @State private var showPartage = false
    @State private var showLibrary = false
    

    var body: some View {
        NavigationStack{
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
                        .background(
                            .purpleChord,
                            in: RoundedRectangle(cornerRadius: 100)
                        )
                }
                
                
                Button {
                    onFinish()
                    showLibrary = true
                } label: {
                    Text("Plus tard")
                        .foregroundStyle(.purpleChord)
                        .underline()
                }
                
                
            } // fin Vstack
            .navigationDestination(isPresented: $showPartage) {
                PartageView()
            }
            .navigationDestination(isPresented: $showLibrary) {
                LibraryView()
            }
            
        }
        
        
    } // Body
} // Struct

#Preview {
    ShareView(onFinish: {})
    .modelContainer(for: [Music.self, Artist.self, SongComment.self], inMemory: true)
    .environment(AppSession())
    .environment(RecommendationsViewModel())
    
}
