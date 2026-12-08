//
//  TabBar.swift
//  RaChord
//
//  Created by Apprenant 99 on 02/12/2026.
//

import SwiftUI

struct TabBar: View {
    
    init() {
            // Couleur des icônes et textes NON sélectionnés
        UITabBar.appearance().unselectedItemTintColor = UIColor(named: "yellowChord")
    }
    
    var body: some View {
        TabView {
            Tab("Bibliothèque", systemImage: "music.note.square.stack"){
                LibraryView()
            }
            Tab("Profil", systemImage: "person"){
                ProfilView()
            }
            Tab("Notifications", systemImage: "bell"){
                NotifView()
            }
            Tab("Partage", systemImage: "arrow.left.arrow.right"){
                PartageView()
            }
        }
        .tint(.redChord)
    }
}
#Preview {
    TabBar()
}
