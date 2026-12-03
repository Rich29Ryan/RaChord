//
//  FinRecommendation.swift
//  RaChord
//
//  Created by apprenant05 on 02/12/2026.
//

import SwiftUI

struct FinRecommendation: View {
    
    @State private var isSelected = false
    
    
    var body: some View {
        NavigationStack{
            
            // Reco
            ZStack (alignment: .center){
                Color(.secondarySystemBackground)
                
                
                HStack{
                    Button {
                        
                    } label: {
                        Image(systemName: "chevron.backward.circle.fill")
                            .foregroundStyle(.purpleChord)
                    }
                    
                    VStack{
                        Text(
                     """
                     Tu as fait le tour des reco de Jeanne ! 🎧 
                     Rendez-vous demain
                     pour de nouvelles découvertes.
                     """
                        )
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.redChord)
                        
                        ButtonPurple(
                            title:
                            """
                            En attendant, 
                            tu peux retrouver 
                            tes titres préférés 
                            dans le Récap !
                            """,
                            isSelected: false,
                            action: { isSelected.toggle()}
                        )
                        .padding(.top,40)
                    }
                    .padding()
                    
                }
                .padding()
                
                
                
                
            }
            .frame(height: 400)
            .clipped()
            
        }
    }
}

#Preview {
    @Previewable @State var isSelected = false
    FinRecommendation()
}
