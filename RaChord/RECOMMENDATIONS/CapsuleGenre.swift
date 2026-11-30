//
//  CapsuleGenre.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import SwiftUI

struct CapsuleGenre: View {
    
    let title: String
      
        
        var body: some View {
           
                    Text(title)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(.purpleChord)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                                Capsule()
                                    .fill(Color.white)
                        )
                        .overlay(
                                Capsule()
                                    .stroke(.purpleChord, lineWidth: 1.5)
                        )
            
            
            
        }
    }

#Preview {
    
        CapsuleGenre(title: "Hello")
}
