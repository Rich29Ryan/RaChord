//
//  ButtonComment.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import SwiftUI

struct ButtonComment: View {
    var isSelected: Bool
    var action: () -> Void
    
    
    var body: some View {
        
        Button(action: action) {
            Image(systemName: "plus.message.fill")
                .foregroundStyle(.yellowChord)
                .font(.title)
                .opacity(isSelected ? 1.0 : 0.6)
                .scaleEffect(isSelected ? 1.1 : 1.0)
        }
        
        
            }
}



#Preview {
    @Previewable @State var isSelected = false
        
        ButtonComment(
            isSelected: isSelected,
            action: {
                isSelected.toggle()
            }
        )
}
