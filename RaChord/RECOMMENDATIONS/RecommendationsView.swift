//
//  RecommendationsView.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import SwiftUI
import SwiftData

struct RecommendationsView: View {
    
    @Environment(\.modelContext) private var modelContext
    @Environment(RecommendationsViewModel.self) private var vm
    
   

    
    var body: some View {
//
        NavigationStack {
            ScrollView {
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
                        
                        
    // MARK: Reco
                        
                        if let music = currentMusic {
                                                swipeableCard(for: music)
                                                    .padding(.horizontal)
                                                    .padding(.vertical, 8)
                        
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
                                    ButtonFavorite (
                                        music: vm.currentMusic,
                                        isFavorite: allFavoriteMusics.containsMusic(vm.currentMusic),
                                        action: {
                                            var updated = allFavoriteMusics
                                                updated.addFavorite(vm.currentMusic, context: modelContext)
                                                try? modelContext.save()
                                            }
                                    )
                                        .shadow(color: .black.opacity(0.5), radius: 5 )
                                        .padding()
                                    
                                }
                            }
                            .frame (maxWidth:.infinity, maxHeight : 400)
                            
                        }
                        //                .frame(maxWidth: .infinity)
                        .frame(height: 400)
                        .clipped()
                        
    // MARK: slider
                        @Bindable var vm = vm
                        
                        HStack(spacing: 10) {
                            Text(vm.formatTime(vm.startTrack))
                                .font(.caption)
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                            
                            Slider(value: $vm.playedTrack, in: vm.startTrack...vm.endTrack, step: 0.01)
                                .tint(.purpleChord)
                            
                            Text("\(vm.formatTime(vm.endTrack)) / \(vm.formatTime(vm.endTrack))")
                                .font(.caption)
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal)
                        
// MARK: Commentaire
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
                            
                            // champs ecrire un commentaire
                            if vm.isCommentSelected {
                                    HStack(spacing: 8) {
                                        TextField("Écrire un commentaire...", text: $vm.newCommentDraft)
                                            .textFieldStyle(.roundedBorder)
                                            .onSubmit {
                                                vm.sendComment()
                                            }

                                        Button {
                                            vm.sendComment()
                                        } label: {
                                            Text("Envoyer")
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 8)
                                                .background(
                                                    Capsule()
                                                        .fill(vm.newCommentDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                                              ? Color.gray.opacity(0.4)
                                                              : Color.purpleChord)
                                                )
                                        }
                                        .buttonStyle(.plain)
                                        .disabled(vm.newCommentDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                                    }
                                    .padding(.vertical)
                                }
                               ///
                            
                            if !vm.sentText.isEmpty {
                                    VStack(alignment: .leading, spacing: 6) {
                                        HStack(spacing: 6) {
                                            Image(systemName: "arrowshape.turn.up.left.fill")
                                                .font(.caption2)
                                                .foregroundStyle(.purpleChord)
                                            Text("Ta réponse à \(vm.people)")
                                                .font(.footnote.weight(.semibold))
                                                .foregroundStyle(.secondary)
                                        }

                                        Text(vm.sentText) // ex. "Ff" ou "Gros coup de cœur !"
                                            .font(.subheadline)
                                            .foregroundStyle(.primary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                                    }
                                    
                            }
                            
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
                                .font(.custom("Outfit-Bold", size: 40))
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
}

#Preview {
    RecommendationsView()
        .modelContainer(for: [Library.self], inMemory: true)
        .environment(RecommendationsViewModel())

}
