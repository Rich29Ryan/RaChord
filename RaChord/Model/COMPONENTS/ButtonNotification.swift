//
//  ButtonNotification.swift
//  RaChord
//
//  Created by apprenant05 on 30/11/2026.
//

import SwiftUI

struct ButtonNotification: View {

        var title: String
        @State var isSelected: Bool
        var action: () -> Void
        
        
        var body: some View {
            Button(action: action) {
                HStack(spacing: 6) {
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    Text(title)
                        .font(.system(size: 16, weight: .regular))
                }
                .foregroundStyle(.purpleChord)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? .purpleChord.opacity(0.12) : Color.white)
                )
                .overlay(
                    Capsule()
                        .stroke(.purpleChord, lineWidth: 1.5)
                )
            }
            .buttonStyle(.plain)
            .animation(.easeInOut(duration: 0.15), value: isSelected)
        }
    }

#Preview {
    @Previewable @State var isSelected = false
        
        ButtonNotification(
            title: "Hello",
            isSelected: isSelected,
            action: {
                isSelected.toggle()
            }
        )
}
