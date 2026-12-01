//
//  LibraryView.swift
//  RaChord
//
//  Created by Apprenant 99 on 30/11/2026.
//

import SwiftUI

struct LibraryView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 30){
            Text("Récap")
                .foregroundStyle(.redChord)
                .font(.custom("Outfit-Bold", size: 24, relativeTo: .title))
                

            Picker(selection: .constant(1), label: Text("Picker")) {
                Text("Tout").tag(1)
                Text("Titres reçus").tag(2)
                Text("Titres partagés").tag(3)
            }
            .pickerStyle(.segmented)
        }
    }
}

#Preview {
    LibraryView()
}
