//
//  FinRecommendation.swift
//  RaChord
//
//  Created by apprenant05 on 02/12/2026.
//

import SwiftUI

struct FinRecommendation: View {
    var hasSeenRecapToday: Bool {
        guard let lastSeenDate = UserDefaults.standard.object(forKey: "lastRecapDate") as? Date else {
            return false
        }
        return Calendar.current.isDateInToday(lastSeenDate)
    }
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
                        hasSeenRecapToday ?
                        AnyView(LibraryView()) : AnyView(RecapView())
                    } label: {
                        Text(hasSeenRecapToday ? "En attendant, tu peux retrouver tous tes titres dans l'historique !" : "En attendant, tu peux retrouver tes titres préférés dans le Récap !")
                            .font(.subheadline.bold())
                            .multilineTextAlignment(.center)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(.purpleChord)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.top,40)
                }
            .padding()
        }
        .frame(height: 400)
    }
}

#Preview {
    NavigationStack{
        FinRecommendation()
    }
}
