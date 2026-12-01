//
//  ButtonFavorite.swift
//  RaChord
//
//  Created by apprenant05 on 01/12/2026.
//

import SwiftUI

struct ButtonFavorite: View {
    
    @State var isFavorite = false

    
    var body: some View {
        

        Button {
            isFavorite.toggle()
            
        } label: {
            if isFavorite == false {
                Image(systemName: "heart")
                    .foregroundStyle(.yellowChord)
                    .font(.title)
            } else {
                Image(systemName: "heart.fill")
                    .foregroundStyle(.yellowChord)
                    .font(.title)
            }
        }

            
            
        }
}

#Preview {
    ButtonFavorite()
}
