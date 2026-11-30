//
//  CardView.swift
//  RaChord
//
//  Created by claudine COR on 30/11/2026.
//

import SwiftUI

struct CardView<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.headline)
            content
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(.systemBackground)))
    }
}

#Preview {
    CardView(title: "Humeur") {
        Text("Contenu de test")
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
