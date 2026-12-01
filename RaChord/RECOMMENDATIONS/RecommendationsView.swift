//
//  RecommendationsView.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import SwiftUI

struct RecommendationsView: View {
    
    var people = "Jeanne"
        
   var example = Music(
        titre: "GOD'S PLAN",
        artist: [Artist(nameArist: "Drake", photoArtist: "")],
        album: "Scorpion",
        genre: [.rap],
        mood: [],
        moment: [],
        energie: [],
        image: "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQZaNVXxAIYGMfsJqr4Jf2bz5WZygK1KGdHBMe1zjntOA&s=10"
            )
    
    var body: some View {
        NavigationStack {
            
        ZStack {
            VStack (alignment: .leading, spacing: 5){
                
                
                
                
                HStack {
                    CapsuleGenre(title: "Calme")
                    CapsuleGenre(title: "Calme")
                    CapsuleGenre(title: "Calme")
                }
                
                Text("\(people) te partage sa sélection du jour ")
                
                // Reco
                ZStack{
                    if example.image.isEmpty {
                        Rectangle()
                            .frame (maxWidth:.infinity, maxHeight : 400)
                    } else {
                        Rectangle()
                            .frame (maxWidth:.infinity, maxHeight : 400)
                    }
                    Rectangle()
                        .frame (maxWidth:.infinity, maxHeight : 400)
                        .background(
                            LinearGradient(
                                colors: [.yellowChord, .clear, . yellowChord],
                                startPoint: .top,
                                endPoint: .bottom)
                        )
                    VStack{
                        HStack{
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.purpleChord)
                            Image(systemName: "play.circle.fill")
                                .foregroundStyle(.purpleChord)
                            Image(systemName: "chevron.forward.circle.fill")
                                .foregroundStyle(.purpleChord)

                            
                            
                        }
                        HStack{
                            
                        }
                    }
                    
                }
                
                // slider
                
                
                // Commentaire
                Text("\(people)")
                    .bold()
                    .foregroundStyle(.purpleChord)
                    Text ("Ma découverte de la semaine!!! ")
                    .italic()
                Image(systemName: "plus.message.fill")
                    .foregroundStyle(.yellowChord)
                    .font(.title)
                
                
                
                
                
                
                
                
                
                
            }
            
            
        }
            
        // navigation bar
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Pour toi")
                    .font(.largeTitle)
                    .font(.custom("Outfit-Black", size: 24))
            }
            ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        // Action à droite
                    } label: {
                        Text("Revenir plus tard")
                            .foregroundStyle(.redChord)
                    }
            }
            
        }
// fin navigation bar
            
    }
            
    }
}

#Preview {
    RecommendationsView()
}
