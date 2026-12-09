import UIKit

enum BadgeID: String, CaseIterable, Codable {
    case firstSteps = "first_steps"
    case perfectionist = "perfectionist"
    case streakThree = "streak_three"
    case apiExplorer = "api_explorer"
    case scholar = "scholar"
    case comboMaster = "combo_master"
    case studySpotter = "study_spotter"
    case fiveQuizzes = "five_quizzes"

    var title: String {
        switch self {
        case .firstSteps: return "First Steps"
        case .perfectionist: return "Perfectionist"
        case .streakThree: return "3-Day Streak"
        case .apiExplorer: return "API Explorer"
        case .scholar: return "Swift Scholar"
        case .comboMaster: return "Combo Master"
        case .studySpotter: return "Study Spotter"
        case .fiveQuizzes: return "Dedicated Learner"
        }
    }

    var description: String {
        switch self {
        case .firstSteps: return "Complete your very first learning quiz."
        case .perfectionist: return "Score 100% on any quiz without skipping."
        case .streakThree: return "Maintain a 3-day active learning streak."
        case .apiExplorer: return "Complete a live Web Service trivia challenge."
        case .scholar: return "Review a micro-lesson briefing before a quiz."
        case .comboMaster: return "Reach a 3+ answer combo streak in one quiz."
        case .studySpotter: return "Check in at a study spot on the Campus Map."
        case .fiveQuizzes: return "Complete 5 quizzes across any categories."
        }
    }

    var iconName: String {
        switch self {
        case .firstSteps: return "flag.checkered"
        case .perfectionist: return "crown.fill"
        case .streakThree: return "flame.fill"
        case .apiExplorer: return "globe.americas.fill"
        case .scholar: return "book.closed.fill"
        case .comboMaster: return "bolt.circle.fill"
        case .studySpotter: return "mappin.and.ellipse"
        case .fiveQuizzes: return "rosette"
        }
    }

    var accentColor: UIColor {
        switch self {
        case .firstSteps: return .systemGreen
        case .perfectionist: return .systemYellow
        case .streakThree: return .systemOrange
        case .apiExplorer: return .systemBlue
        case .scholar: return .systemIndigo
        case .comboMaster: return .systemPurple
        case .studySpotter: return .systemTeal
        case .fiveQuizzes: return .systemPink
        }
    }

    var bonusXP: Int {
        switch self {
        case .firstSteps: return 25
        case .perfectionist: return 75
        case .streakThree: return 60
        case .apiExplorer: return 50
        case .scholar: return 30
        case .comboMaster: return 40
        case .studySpotter: return 30
        case .fiveQuizzes: return 100
        }
    }
}

