import Foundation

final class HomeViewModel {
    var user: UserProfile? {
        AuthService.shared.currentUser
    }

    var greetingText: String {
        let name = user?.displayName ?? "Learner"
        return "Hello, \(name)"
    }

    var levelBadgeText: String {
        guard let user = user else { return "Level 1 • Novice Explorer" }
        return "Level \(user.level) • \(user.levelTitle)"
    }

    var xpSummaryText: String {
        guard let user = user else { return "0 XP" }
        return "\(user.xp) XP (\(user.xpToNextLevel) XP to Lv.\(user.level + 1))"
    }

    var levelProgress: Float {
        user?.levelProgress ?? 0.0
    }

    var streakSummaryText: String {
        guard let user = user else { return "1 Day Streak" }
        let suffix = user.streakDays == 1 ? "Day" : "Days"
        return "\(user.streakDays) \(suffix) Streak  •  \(user.streakFreezes) Freeze Shield"
    }

    var weakTopicRecommendation: (category: QuizCategory, detailText: String) {
        let rec = GamificationService.shared.recommendedWeakCategory(from: HistoryStorage.shared.results)
        if let avg = rec.averageScore {
            return (rec.category, "Avg \(Int(avg.rounded()))% — Boost this topic for +25 bonus XP")
        } else {
            return (rec.category, "Not attempted yet — Try a short 5-question session")
        }
    }

    var rewardRulesMessage: String {
        """
        How Gamification Rewards Work:
        • +15 XP per correct answer
        • Combo Streak: 3+ in a row gives bonus XP (up to 2x multiplier!)
        • Perfect Score (100%): +30 Bonus XP
        • Micro-Lesson Study: +15 XP per topic reviewed
        • Live Web Challenge: +20 Bonus XP
        • Every 150 XP levels you up and earns a Streak Freeze shield!
        """
    }
}

