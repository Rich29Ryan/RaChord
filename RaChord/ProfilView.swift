//
//  ProfilView.swift
//  RaChord
//
//  Created by claudine COR on 30/11/2026.
//

import SwiftUI


struct ProfilView: View {
    @AppStorage("prenom") private var prenom = ""
    @State private var genres: Set<Genres> = []
    @State private var recherche = ""
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Profil").font(.custom("Outfit-Bold", size: 40))
                    .foregroundStyle(Color(.redChord))

                Image("avatar")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 150, height: 150)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.yellowChord, lineWidth: 4))
                    .frame(maxWidth: .infinity)

                Text("Mon prénom").font(.headline).foregroundStyle(Color.yellowChord)
                TextField("Ton prénom", text: $prenom)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray5))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(.purpleChord, lineWidth: 1.5)
                            )
                    )

                Text("Mes genres préférés").font(.headline).foregroundStyle(Color.yellowChord)
                GenreCase(selection: $genres)

                Text("Mes artistes du moment").font(.headline).foregroundStyle(Color.yellowChord)
                
                
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray5))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.purpleChord, lineWidth: 1.5)
                        )
                    
                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.purpleChord)
                        
                        TextField(
                            "",
                            text: $recherche,
                            prompt: Text("Search").foregroundColor(.purpleChord)
                        )
                        .foregroundColor(.purpleChord)
                        
                        Image(systemName: "mic.fill")
                            .foregroundColor(.purpleChord)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(Color(.systemGray4))
                    )
                    .padding(16)
                }
                .fixedSize(horizontal: false, vertical: true)

                PrimaryButton(title: "Enregistrer mes modifications") {
                    
                }
                .frame(maxWidth: .infinity)
            }
            .padding()
        }
    }
}

#Preview { ProfilView() }
