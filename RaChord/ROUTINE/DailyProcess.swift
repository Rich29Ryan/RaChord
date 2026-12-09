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

    var currentStep: WorkflowStep = .selectMusic

    func goToNextStep() {
        switch currentStep {
        case .selectMusic:
            currentStep = .commentMusic

        case .commentMusic:
            currentStep = .preferences

        case .preferences:
            currentStep = .recommendations

        case .recommendations:
            currentStep = .completed

        case .completed:
            break
        }
    }
}
