//
//  LibraryView.swift
//  RaChord
//
//  Created by Apprenant 99 on 30/11/2026.
//

import SwiftUI
import SwiftData

struct LibraryView: View {
    @State private var isShowingRecap = false
    @Query(sort: \LibraryModel.addedDate, order: .reverse) private var libraries: [LibraryModel]
    private let vm = LibraryViewModel()
    private let columns = [
        GridItem(.flexible(minimum: 0), spacing: 8, alignment: .topLeading),
        GridItem(.flexible(minimum: 0), alignment: .topLeading)
    ]

    @State private var isGridView = false
    @State private var selectedFilter = 1

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Historique")
                .foregroundStyle(.redChord)
                .font(.custom("Outfit-Bold", size: 40))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal)

            HStack {
                Spacer()
                Button {
                    withAnimation(.snappy) {
                        isGridView = true
                    }
                } label: {
                    Image(systemName: "square.grid.2x2")
                }
                .foregroundStyle(isGridView ? .redChord : .white)
                Button {
                    withAnimation(.snappy) {
                        isGridView = false
                    }
                } label: {
                    Image(systemName: "list.star")
                }
                .foregroundStyle(isGridView ? .white : .redChord)
            }
            .padding(.horizontal)

            filterPicker
                .pickerStyle(.segmented)
                .padding(.horizontal)

            libraryPage(for: selectedFilter)
        }
        .padding(.top)
        .background {
            Image("RaBackground")
                .resizable()
                .ignoresSafeArea()
        }
    }

    private var filterPicker: some View {
        Picker("Filtre", selection: $selectedFilter.animation(.snappy)) {
            Text("Tout").tag(1)
            Text("Titres reçus").tag(2)
            Text("Titres partagés").tag(3)
            Text("Favoris").tag(4)
                .font(.custom("Outfit-Light", size: 15))
        }
    }

    private func libraryPage(for filter: Int) -> some View {
        let groups = vm.groupedItems(from: libraries, for: filter)

        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                ForEach(groups.keys.sorted(by: >), id: \.self) { date in
                    Text(date, format: .dateTime.day().month(.wide).year())
                    if isGridView {
                        LazyVGrid(columns: columns, alignment: .leading, spacing: 15) {
                            ForEach(groups[date] ?? []) { morceau in
                                SongCellView(morceau: morceau)
                            }
                        }
                    } else {
                        ForEach(groups[date] ?? []) { morceau in
                            VStack(spacing: 0) {
                                SongRowView(morceau: morceau)
                                    .padding(.vertical, 12)
                                
                                Divider()
                                    .background(Color.white.opacity(0.3))
                                    .padding(.horizontal)
                            }
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    LibraryView()
        .modelContainer(for: [LibraryModel.self, Music.self, Artist.self], inMemory: true)
}
