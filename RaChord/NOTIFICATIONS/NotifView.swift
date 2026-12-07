//
//  NotifView.swift
//  RaChord
//
//  Created by apprenant05 on 07/12/2026.
//

import SwiftUI


enum ReactionFilter: String, CaseIterable, Identifiable {
    case all = "Tout"
    case unread = "Non lues"
    case read = "Lues"

    var id: String { rawValue }
}

struct ReactionItem: Identifiable {
    let id = UUID()
    let message: String
    let author: String
    let date: String
    let avatarName: String
    let isRead: Bool
}

struct NotifView: View {
    
    @State private var selectedFilter: ReactionFilter = .all

        private let reactions: [ReactionItem] = [
            ReactionItem(
                message: "J’adoore!! Merci pour le partage. C’est une pépite!!",
                author: "Leo",
                date: "19/11/2026",
                avatarName: "avatar_leo",
                isRead: false
            ),
            ReactionItem(
                message: "Je ne connaissais pas du tout, belle claque musicale !",
                author: "Leo",
                date: "19/11/2026",
                avatarName: "avatar_leo",
                isRead: false
            ),
            ReactionItem(
                message: "Gros coup de cœur direct, je la mets en boucle !",
                author: "Clara",
                date: "18/11/2026",
                avatarName: "avatar_clara",
                isRead: true
            ),
            ReactionItem(
                message: "Parfait pour la route ou une session sport, j'adhère à 100 % !",
                author: "Lili",
                date: "10/11/2026",
                avatarName: "avatar_lili",
                isRead: true
            )
        ]

        private var filteredReactions: [ReactionItem] {
            switch selectedFilter {
            case .all:
                return reactions
            case .unread:
                return reactions.filter { !$0.isRead }
            case .read:
                return reactions.filter { $0.isRead }
            }
        }

    var body: some View {
        NavigationStack{
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    
                    HStack(spacing: 10) {
                        ForEach(ReactionFilter.allCases) { filter in
                            ButtonNotification(
                                title: filter.rawValue,
                                isSelected: selectedFilter == filter,
                                action: {
                                    selectedFilter = filter
                                }
                            )
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 24) {
                        ForEach(filteredReactions) { item in
                            HStack(alignment: .center, spacing: 14) {
                                avatarView(named: item.avatarName)
                                
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(item.message)
                                        .font(.body.weight(item.isRead ? .regular : .semibold))
                                        .foregroundStyle(Color(red: 0.13, green: 0.13, blue: 0.15))
                                    
                                    Text("\(item.author) - \(item.date)")
                                        .font(.subheadline)
                                        .foregroundStyle(Color(red: 0.72, green: 0.25, blue: 0.92))
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, )
                .padding(.bottom, 32)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Réactions reçues")
                        .font(.custom("Outfit-Bold", size: 38))
                        .foregroundStyle(Color(.redChord))
                }
            }
            // fin toolbar
        }
        } // fin body

        @ViewBuilder
        private func avatarView(named: String) -> some View {
            Group {
                if UIImage(named: named) != nil {
                    Image(named)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .padding(10)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 76, height: 76)
            .background(Color(white: 0.94))
            .clipShape(Circle())
            .overlay {
                Circle()
                    .stroke(Color(red: 0.96, green: 0.76, blue: 0.08), lineWidth: 4)
            }
        } // fin view builder
    
    } // fin struc


#Preview {
    NotifView()
}
