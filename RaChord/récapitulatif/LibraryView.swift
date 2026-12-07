//
//  LibraryView.swift
//  RaChord
//
//  Created by Apprenant 99 on 30/11/2026.
//

import SwiftUI

struct LibraryView: View {
    var body: some View {
        ZStack{
            Image("RaBackground")
             .resizable()
             
             .ignoresSafeArea()
        VStack(alignment: .leading, spacing: 30){
            Text("Récap")
                .padding()
                .foregroundStyle(.redChord)
                .font(.custom("Outfit-Bold", size: 40))
            Spacer()
            Picker(selection: .constant(1), label: Text("Picker")) {
                Text("Tout").tag(1)
                Text("Titres reçus").tag(2)
                Text("Titres partagés").tag(3)
                Text("Favoris").tag(4)
            }
            .pickerStyle(.segmented)
            Spacer()
        }
            }
        }
    }
//appeler en @query le tableau afin de faire le picker

#Preview {
    LibraryView()
}
