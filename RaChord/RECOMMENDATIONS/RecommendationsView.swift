//
//  RecommendationsView.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import SwiftUI

struct RecommendationsView: View {
    
    @Environment(RecommendationsViewModel.self) private var vm
    
    
    var body: some View {
//        
//        RecommendationsView()
//                    .environment(recommendationsVM)
//
        NavigationStack {
            
        ZStack {
            VStack (alignment: .leading, spacing: 5){
                
                
                
                
                HStack {
                    CapsuleGenre(title: "Calme")
                    CapsuleGenre(title: "Calme")
                    CapsuleGenre(title: "Calme")
                }
                .padding(.top)
                .padding(.horizontal)
                .padding(.bottom, 5)
                
                Text("\(vm.people) te partage sa sélection du jour ")
                    .padding(.horizontal)
                    .padding(.bottom, 16)

                
                // Reco
                ZStack{
                    if let url = URL(string: vm.currentMusic.image), !vm.currentMusic.image.isEmpty {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let image):image
                                    .resizable()
                                    .scaledToFill()
                            case .failure, .empty:
                                Color.gray.opacity(0.3)
                            @unknown default:
                                Color.gray.opacity(0.3)
                            }
                        }
                        .clipped()
                    } else {
                        Color.gray.opacity(0.3)
                    }
                    
                    // Dégradé au-dessus de l'image
                    LinearGradient(
                        colors: [.yellowChord.opacity(0.3), .clear, .yellowChord.opacity(0.3)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    
                    
                    HStack{
                        Button {
                            
                        } label : {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.redChord)
                        }
                        Spacer()
                        Button {
                            vm.togglePlay()
                        } label : {
                            Image(systemName: "play.circle.fill")
                            .foregroundStyle(.purpleChord.opacity(0.8))
                            .font(.system(size: 200))
                        }
                        Spacer()
                        Button {
                        
                        } label : {
                            Image(systemName: "chevron.forward.circle.fill")
                            .foregroundStyle(.purpleChord)
                    }
                    }
                    .padding()
                    
                    VStack {
                        Spacer()
                        
                        Spacer()
                        HStack{
                            VStack (alignment:.leading){
                                Text(vm.currentMusic.titre)
                                    .font(.system(size: 30,weight: .semibold))
                                Text(vm.currentMusic.artist.first?.nameArist ?? "")
                            }
                            .padding()
                            .foregroundStyle(.white)
                            Spacer()
                            ButtonFavorite(isFavorite: false)
                                .shadow(color: .black.opacity(0.5), radius: 5 )
                                .padding()
                              
                        }
                    }
                    .frame (maxWidth:.infinity, maxHeight : 400)

                }
//                .frame(maxWidth: .infinity)
                .frame(height: 400)
                .clipped()
                
                // slider
//                Slider(value: $vm.playedTrack, in : vm.startTrack ...vm.endTrack, step:0.01)
//                    .tint(.purpleChord)
                
                // Commentaire
                VStack (alignment: .leading){
                    Text("\(vm.people)")
                        .bold()
                        .foregroundStyle(.purpleChord)
                    Text (vm.commentText)
                        .italic()
                    ButtonComment(isSelected: vm.isCommentSelected) {
                        vm.writeComment()
                    }
                    .frame(maxWidth: .infinity, alignment: .topTrailing)
                }
                .safeAreaPadding()
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
                .padding(.horizontal)
                .padding(.top, 16)
                
              
                
                
                
                
                
                
                
            }
            
            
        }
            
        // navigation bar
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Pour toi")
                    .font(.largeTitle)
                    .font(.custom("Outfit-ExtraBold", size: 24))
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
        .environment(RecommendationsViewModel())
}
