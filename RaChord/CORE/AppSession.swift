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

    @ObservationIgnored
    @AppStorage("lastDailyShareShownAt") private var lastShareShownAt: Double = 0

    func evaluateDailyShare() {
        guard lastShareShownAt > 0 else {
            showsDailyShare = true
            return
        }
        let lastShown = Date(timeIntervalSince1970: lastShareShownAt)
        showsDailyShare = !Calendar.current.isDateInToday(lastShown)
    }

    func markDailyShareAsShown() {
        lastShareShownAt = Date.now.timeIntervalSince1970
    }

    func resetDailyShare() {
        lastShareShownAt = 0
        evaluateDailyShare()
    }
}

