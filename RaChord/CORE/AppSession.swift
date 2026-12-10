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

    init() { print(">>> AppSession CRÉÉ <<<") }

    var selectedTab: TabBar.Onglet = .bibliotheque {
        didSet {
            print(">>> selectedTab modifié : \(oldValue) → \(selectedTab)")
            print(Thread.callStackSymbols.joined(separator: "\n"))
        }
    }

    @ObservationIgnored
    @AppStorage("lastDailyShareShownAt") private var lastShareShownAt: Double = 0

    func evaluateDailyShare() {
        guard lastShareShownAt > 0 else {
            showsDailyShare = true
            selectedTab = .partage
            return
        }
        let lastShown = Date(timeIntervalSince1970: lastShareShownAt)
        let shouldShow = !Calendar.current.isDateInToday(lastShown)
        showsDailyShare = shouldShow
        if shouldShow {
            selectedTab = .partage
        }
    }

    func markDailyShareAsShown() {
        lastShareShownAt = Date.now.timeIntervalSince1970
        showsDailyShare = false
    }

    func resetDailyShare() {
        lastShareShownAt = 0
        evaluateDailyShare()
    }
} 
