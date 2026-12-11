//
//  ShareView.swift
//  RaChord
//
//  Created by Apprenant 106 on 30/11/2026.
//

import SwiftUI

struct ShareView: View {
    var onStart: () -> Void
    var onFinish: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Choisis et reçois tes reco du jour")
                .font(.custom("Outfit-Bold", size: 30))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)
                .padding(.horizontal)

            Button(action: onStart) {
                Text("C'est parti")
                    .font(.custom("Outfit-Bold", size: 17))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(.purpleChord, in: Capsule())
            }

            Button("Plus tard", action: onFinish)
                .font(.custom("Outfit-Medium", size: 16))
                .foregroundStyle(.white)
                .underline()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Image("RaBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
    }
}

#Preview {
    ShareView(onStart: {}, onFinish: {})
}
