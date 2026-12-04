//
//  FinRecommendation.swift
//  RaChord
//
//  Created by apprenant05 on 02/12/2026.
//

import SwiftUI

struct FinRecommendation: View {
    var people: String = "Jeanne"
    var onBack: (() -> Void)? = nil
    @State private var isSelected = false

    var body: some View {
        ZStack {
            Color(.secondarySystemBackground)
            

                VStack(spacing: 16) {
                    Text(
                        """
                        Tu as fait le tour des reco de \(people) ! 🎧

                        Rendez-vous demain
                        pour de nouvelles découvertes.
                        """
                    )
                    .multilineTextAlignment(.center)

                    NavigationLink {
                        // Remplacez RecapView() par le nom exact de votre vue bibliothèque / récapitulatif
                        RecapView()
                    } label: {
                        Text("En attendant, tu peux retrouver tes titres préférés dans le Récap !")
                            .font(.subheadline.bold())
                            .multilineTextAlignment(.center)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(.purpleChord)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
            .padding()
        }
        .frame(height: 400)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    @Previewable @State var isSelected = false
    FinRecommendation()
}
