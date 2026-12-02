//
//  TabBar.swift
//  RaChord
//
//  Created by Apprenant 99 on 02/12/2026.
//

import SwiftUI

struct TabBar: View {
    var body: some View {
        TabView {
            Tab("Bibliothèque", systemImage: "music.note.square.stack"){
                
            }
            Tab("Profil", systemImage: "person"){
            }
            Tab("Notifications", systemImage: "bell"){
                
            }
        }
    }
}
#Preview {
    TabBar()
}
