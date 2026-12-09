//
//  ButtonPurple.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import SwiftUI

struct ButtonPurple: View {
    var title: String
    var isSelected: Bool
    var isFullWidth: Bool = false
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Outfit-Bold", size: 17))
                .foregroundStyle(isSelected ? .purpleChord : .white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .frame(maxWidth: isFullWidth ? .infinity : nil)
                .background(
                    Capsule()
                        .fill(isSelected ? .purpleChord.opacity(0.2) : .purpleChord)
                )
                .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    @Previewable @State var isSelected = false
    
    VStack(spacing: 20) {
        ButtonPurple(
            title: "Bouton standard",
            isSelected: isSelected,
            action: { isSelected.toggle() }
        )
        
        ButtonPurple(
            title: "Bouton pleine largeur",
            isSelected: isSelected,
            isFullWidth: true,
            action: { isSelected.toggle() }
        )
    }
    .padding()
}
