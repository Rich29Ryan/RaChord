//
//  LibraryViewModel.swift
//  RaChord
//
//  Created by Apprenant 99 on 30/11/2026.
//

import Foundation
import SwiftUI
import SwiftData

// @query LibraryModel

@Observable
class LibraryViewModel { //sert à récuperer les infos qui vont s'afficher dans le tableau récap
    struct DisplayedLibraryItem: Identifiable {
        let id = UUID()
        let libraryInfo : LibraryModel
        let songDetails : ITunesSong
        var shouldShowDailyRecap = false
        // on appelle les var présentes dans musicLibrary pour pouvoir les réutiliser dans LibraryView
    }
    
    var displayItems : [DisplayedLibraryItem] = [] //correspond aux chansons qui ont été envoyées reçues et favorites
    var selectedCategoryFilter: Category? = nil // permet de retenir en mémoire quel bouton du filtre à été sélectionné par user, il commence vide.
    var filteredItems : [DisplayedLibraryItem] {
        guard let activeFilter = selectedCategoryFilter
                else {
            return displayItems
        }
        return displayItems.filter { morceau in morceau.libraryInfo.hasCategory(activeFilter)
            // si activefilter contient une categorie selectionnée alors afiicher, else afficher displayItems qui est un tableau vide
        }
    }
    func groupedItems(for filter: Int) -> [String: [DisplayedLibraryItem]] {
        var itemsToGroup = filteredItems
        switch filter {
        case 2 :
            itemsToGroup = filteredItems.filter {
                $0.libraryInfo.hasCategory(.received)}
            case 3 :
            itemsToGroup = filteredItems.filter {
                $0.libraryInfo.hasCategory(.shared)}
                    case 4 :
                    itemsToGroup = filteredItems.filter {
                        $0.libraryInfo.hasCategory(.favorite)}
        default: break
        }
        return Dictionary(grouping: itemsToGroup) {
            morceau in // propriété calculée;
            return String(morceau.libraryInfo.addedDate)
            //pour chaque chanson filtrée ajoutée à la même date, afficher celle-ci à l'aide d'un string
        }
    }
    //filtre pour picker
}
