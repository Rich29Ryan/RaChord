//
//  TabBar.swift
//  RaChord
//
//  Created by Apprenant 99 on 02/12/2026.
//

import SwiftUI

struct TabBar: View {
    init() {
        UITabBar.appearance().unselectedItemTintColor = UIColor(named: "yellowChord")
    }

    var body: some View {
        TabView {
            Tab("Bibliothèque", systemImage: "music.note.square.stack") {
                NavigationStack {
                    LibraryView()
                }
            }
            Tab("Profil", systemImage: "person") {
                NavigationStack {
                    ProfilView()
                }
            }
            Tab("Notifications", systemImage: "bell") {
                NavigationStack {
                    NotifView()
                }
            }
            Tab("Partage", systemImage: "arrow.left.arrow.right") {
                NavigationStack {
                    PartageView()
                }
            }
        }
        .tint(.redChord)
    }
}

#Preview {
    TabBar()
}

