//
//  LibraryViewModel.swift
//  RaChord
//
//  Created by Apprenant 99 on 30/11/2026.
//

import Foundation
import SwiftUI
import SwiftData

struct DisplayItem {
   // @query LibraryModel
}
@Observable
class LibraryViewModel {
        var isConfigured = false
        var selectedCategoryFilter: Category? = nil
}
//appeler en @query le tableau afin de faire le picker
//filtre pour picker
