import Foundation
import SwiftUI
import SwiftData
import Observation

enum WorkflowStep: String, Codable {
    case selectMusic
    case commentMusic
    case preferences
    case recommendations
    case completed
}

struct DailyProcess: Codable {

    var date: Date
    var currentStep: WorkflowStep
    var sharedMusicIDs: [Int]
    var preferences: Preferences
    var receivedMusicIDs: [Int]
    var isCompleted: Bool
}

struct Recommendation: Codable, Identifiable {

    var id: Int {
        iTunesID
    }

    var iTunesID: Int
    var comment: String
    var people: String
}


@MainActor
@Observable
final class DailyProcessViewModel {

    private static let stepKey = "dailyProcessStep"
    private static let dateKey = "dailyProcessDate"

    var currentStep: WorkflowStep = .selectMusic

    init() {
        currentStep = Self.loadStepIfToday() ?? .selectMusic
    }

    func goToNextStep() {
        switch currentStep {
        case .selectMusic:     currentStep = .commentMusic
        case .commentMusic:    currentStep = .preferences
        case .preferences:     currentStep = .recommendations
        case .recommendations: currentStep = .completed
        case .completed:       break
        }
        save()
    }

    /// À appeler quand l'app revient au premier plan.
    /// Retourne true si on vient de repartir à zéro (nouveau jour).
    @discardableResult
    func resetIfNewDay() -> Bool {
        guard Self.loadStepIfToday() == nil, currentStep != .selectMusic else { return false }
        currentStep = .selectMusic
        return true
    }

    private func save() {
        UserDefaults.standard.set(currentStep.rawValue, forKey: Self.stepKey)
        UserDefaults.standard.set(Date(), forKey: Self.dateKey)
    }

    private static func loadStepIfToday() -> WorkflowStep? {
        guard let date = UserDefaults.standard.object(forKey: dateKey) as? Date,
              Calendar.current.isDateInToday(date),
              let raw = UserDefaults.standard.string(forKey: stepKey),
              let step = WorkflowStep(rawValue: raw) else { return nil }
        return step
    }
}


#if DEBUG
enum DebugReset {
    static func dailyProcess() {
        ["dailyProcessStep", "dailyProcessDate",
         "dailySelectedSongs", "dailySelectedSongsDate",
         "lastDailyShareShownAt"].forEach {
            UserDefaults.standard.removeObject(forKey: $0)
        }
    }

    static func onboarding() {
        UserDefaults.standard.removeObject(forKey: "raChord.onboarding.completed")
    }
}
#endif
