//
//  AppSession.swift
//  RaChord
//
//  Created by claudine COR on 08/12/2026.
//
import SwiftUI
import Observation

@MainActor
@Observable
final class AppSession {
    var showsDailyShare = false
    var selectedTab: TabBar.Onglet = .bibliotheque

    @ObservationIgnored
    @AppStorage("lastDailyShareShownAt") private var lastShareShownAt: Double = 0

//    init() {
//        evaluateDailyShare()
//    }

    /// Affiche ShareView seulement si elle n'a pas déjà été montrée aujourd'hui,
    /// et enregistre immédiatement qu'elle l'a été.
    func evaluateDailyShare() {
        let alreadyShownToday: Bool = {
            guard lastShareShownAt > 0 else { return false }
            let lastShown = Date(timeIntervalSince1970: lastShareShownAt)
            return Calendar.current.isDateInToday(lastShown)
        }()

        guard !alreadyShownToday else {
            showsDailyShare = false
            return
        }

        showsDailyShare = true
        lastShareShownAt = Date.now.timeIntervalSince1970   // marqué dès l'affichage
    }

    /// Ferme ShareView (boutons « C'est parti » / « Plus tard »).
    func dismissDailyShare() {
        showsDailyShare = false
    }

    func resetDailyShare() {
        lastShareShownAt = 0
        evaluateDailyShare()
    }
}
