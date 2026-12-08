//
//  LibraryView.swift
//  RaChord
//
//  Created by Apprenant 99 on 30/11/2026.
//

import SwiftUI

struct LibraryView: View {
    @State private var vm = LibraryViewModel() // connecter View à VM
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    @State private var isGridView = false
    var body: some View {
        ZStack{
            Image("RaBackground")
                .resizable()
            
                .ignoresSafeArea()
            VStack(alignment: .leading, spacing: 30){
                Text("Historique")
                    .padding()
                    .foregroundStyle(.redChord)
                    .font(.custom("Outfit-Bold", size: 40))
                //Button()
                Spacer()
                Picker(selection: .constant(1), label: Text("Picker")) {
                    Text("Tout").tag(1)
                    Text("Titres reçus").tag(2)
                    Text("Titres partagés").tag(3)
                    Text("Favoris").tag(4)
                        .font(.custom("Outfit-Light", size: 15))
                }
                .pickerStyle(.segmented)
                ScrollView{
                    VStack(alignment: .leading, spacing: 20){
                        ForEach(vm.groupedItems.keys.sorted(), id: \.self) {  date in
                            Text(date) // permet de créer la boucle qui lit chaque date dans l'ordre
                            if isGridView {
                                LazyVGrid(columns: columns, spacing: 15){
                                    ForEach(vm.groupedItems[date] ?? [], id: \.id){ morceau in
                                      
                                        
                                        //sécurité dans le cas où le for each ne trouve pas d'éléments à cette date
                                    }
                                }
                            } else {
                                ForEach(vm.groupedItems[date] ?? [], id: \.id){ morceau in
                                   
                                            
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
//appeler en @query le tableau afin de faire le picker

#Preview {
    LibraryView()
}
