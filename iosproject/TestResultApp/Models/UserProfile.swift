import Foundation

struct UserProfile: Codable {
    let username: String
    var displayName: String
    var xp: Int
    var streakDays: Int
    var streakFreezes: Int
    var lastActiveDateString: String
    var unlockedBadgeIds: [String]
    var soundEnabled: Bool
    var watchedLessonCategories: [String]
    var checkedInStudySpots: [String]
    var isGuest: Bool

    static let xpPerLevel = 150

    var level: Int {
        max(1, (xp / Self.xpPerLevel) + 1)
    }

    var levelTitle: String {
        switch level {
        case 1: return "Novice Explorer"
        case 2: return "Swift Apprentice"
        case 3: return "UIKit Builder"
        case 4: return "Algorithm Crafter"
        case 5: return "Systems Architect"
        default: return "Grandmaster Dev"
        }
    }

    var xpIntoCurrentLevel: Int {
        xp % Self.xpPerLevel
    }

    var levelProgress: Float {
        Float(xpIntoCurrentLevel) / Float(Self.xpPerLevel)
    }

    var xpToNextLevel: Int {
        Self.xpPerLevel - xpIntoCurrentLevel
    }

    func hasUnlocked(_ badge: BadgeID) -> Bool {
        unlockedBadgeIds.contains(badge.rawValue)
    }
}

