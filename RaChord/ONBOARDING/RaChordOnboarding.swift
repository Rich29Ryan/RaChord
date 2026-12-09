//
//  RaChordOnbor.swift
//  RaChord
//
//  Created by Apprenant 106 on 04/12/2026.
//


import SwiftUI

/// Affiche l’onboarding au premier lancement, puis laisse la main à l’application.
struct RaChordOnboardingGate<Content: View>: View {
    @AppStorage("raChord.onboarding.completed") private var hasCompletedOnboarding = false

    private let onCreateAccount: () -> Void
    private let content: () -> Content

    init(
        onCreateAccount: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.onCreateAccount = onCreateAccount
        self.content = content
    }

    var body: some View {
        if hasCompletedOnboarding {
            content()
        } else {
            RaChordOnboardingView {
                hasCompletedOnboarding = true
                onCreateAccount()
            } onSkip: {
                hasCompletedOnboarding = true
            }
        }
    }
}

struct RaChordOnboardingView: View {
    private struct Step {
        let title: String
        let description: String
        let icon: String
    }

    private let steps = [
        Step(
            title: "Bienvenue sur RaChord",
            description: "Partage les morceaux que tu écoutes et découvre ceux que les autres te recommandent.",
            icon: "music.note.house.fill"
        ),
        Step(
            title: "Partage ton titre du jour",
            description: "Fais découvrir à tes amis le morceau qui tourne en boucle chez toi.",
            icon: "music.note.list"
        ),
        Step(
            title: "Découvre de nouveaux sons",
            description: "Explore les recommandations et retrouve tes coups de cœur dans tes favoris.",
            icon: "heart.fill"
        )
    ]

    @State private var currentStep = 0

    let onCreateAccount: () -> Void
    let onSkip: () -> Void

    var body: some View {
        let step = steps[currentStep]

        ScrollView {
            VStack(spacing: 28) {
                Button("Passer", action: onSkip)
                    .font(.custom("Outfit-Medium", size: 17))
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 18)
                    .frame(minHeight: 44)
                    .background(.regularMaterial, in: Capsule())
                    .frame(maxWidth: .infinity, alignment: .trailing)

                VStack(spacing: 16) {
                    Image(systemName: step.icon)
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundStyle(.purpleChord)
                        .frame(width: 100, height: 100)
                        .background(.yellowChord, in: Circle())
                        .accessibilityHidden(true)

                    Text(step.title)
                        .font(.custom("Outfit-Bold", size: 36, relativeTo: .largeTitle))
                        .accessibilityAddTraits(.isHeader)

                    Text(step.description)
                        .font(.custom("Outfit-Regular", size: 18))
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28))

                HStack(spacing: 8) {
                    ForEach(steps.indices, id: \.self) { index in
                        Capsule()
                            .fill(index == currentStep ? Color.purpleChord : Color.secondary)
                            .frame(width: index == currentStep ? 24 : 8, height: 8)
                    }
                }
                .padding(12)
                .background(.regularMaterial, in: Capsule())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Étape \(currentStep + 1) sur \(steps.count)")

                if currentStep < steps.count - 1 {
                    ButtonPurple(title: "Suivant", isSelected: false) {
                        currentStep += 1
                    }
                } else {
                    ButtonPurple(title: "Créer un compte", isSelected: false, action: onCreateAccount)
                }
            }
            .font(.custom("Outfit-Medium", size: 17))
            .frame(maxWidth: 480)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .background {
            Image("RaBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
    }
}

#Preview("Onboarding RaChord") {
    RaChordOnboardingView(onCreateAccount: {}, onSkip: {})
}
