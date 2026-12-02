//
//  AleeshaView.swift
//  RaChord
//
//  Created by Apprenant 99 on 27/11/2026.
//

import SwiftUI

struct AleeshaView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [ .yellow, .yellow,  .orange, .redChord, .indigo, .purple]),
                startPoint: .topTrailing,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            
            Text("la vue de aleesha")
            
        }
            
        }
    }
    
    #Preview {
        AleeshaView()
    }

