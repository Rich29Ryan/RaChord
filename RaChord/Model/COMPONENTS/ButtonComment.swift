//
//  ButtonComment.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import SwiftUI

struct ButtonComment: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    
    var body: some View {
        
        Button(action: action) {
            Image(systemName: "plus.message.fill")
                .foregroundStyle(.yellowChord)
                .font(.title)
        }
        
        
            }
}



#Preview {
    @Previewable @State var isSelected = false
        
        ButtonComment(
            title: "Hello",
            isSelected: isSelected,
            action: {
                isSelected.toggle()
            }
        )
}
