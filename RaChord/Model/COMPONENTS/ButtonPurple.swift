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
    var action: () -> Void
    
    
    var body: some View {
        
        Button(action: action) {
            Text(title)
                .foregroundStyle(isSelected ? .purpleChord : .white)
                .multilineTextAlignment(.center)
                .foregroundStyle(.purpleChord)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(
                    Capsule()
                        .fill(isSelected ? .purpleChord.opacity(0.2): .purpleChord)
                )
        }
        
        
        .buttonStyle(.plain)
        
        
            }
}



#Preview {
    @Previewable @State var isSelected = false
        
        ButtonPurple(
            title: "Hello",
            isSelected: isSelected,
            action: {
                isSelected.toggle()
            }
        )
}
