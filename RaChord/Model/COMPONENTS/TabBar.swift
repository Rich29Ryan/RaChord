//
//  TabBar.swift
//  RaChord
//
//  Created by Apprenant 99 on 02/12/2026.
//

import SwiftUI
import SwiftData

struct TabBar: View {
    enum Onglet: Hashable {
        case bibliotheque, profil, notifications, partage
    }
    
    @Environment(AppSession.self) private var session
    @State private var partagePath = NavigationPath()
    
    var body: some View {
        @Bindable var bindableSession = session
        
        TabView(selection: $bindableSession.selectedTab) {


            Tab("Bibliothèque", systemImage: "music.note.square.stack", value: Onglet.bibliotheque) {
                NavigationStack {
                    LibraryView()
                }
            }
            
            Tab("Profil", systemImage: "person", value: Onglet.profil) {
                NavigationStack {
                    ProfilView()
                }
            }
            
            Tab("Notifications", systemImage: "bell", value: Onglet.notifications) {
                NavigationStack {
                    NotifView()
                }
            }
            
            Tab("Partage", systemImage: "arrow.left.arrow.right", value: Onglet.partage) {
                NavigationStack {
                    PartageView()
                }
            }
        }
        .tint(.redChord)
        .onChange(of: session.selectedTab) { oldValue, newValue in
            print("CHANGEMENT ONGLET :", oldValue, "→", newValue)
        }
    }
    
}

#Preview {
    TabBar()
        .environment(AppSession())
        .environment(RecommendationsViewModel())
        .environment(PreferencesStore())
        .modelContainer(for: [Music.self, Artist.self, SongComment.self, LibraryModel.self], inMemory: true)
}
