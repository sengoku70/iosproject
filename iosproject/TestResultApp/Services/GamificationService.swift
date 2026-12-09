import Foundation

struct QuizRewardOutcome {
    let xpEarned: Int
    let previousLevel: Int
    let newLevel: Int
    let newlyUnlockedBadges: [BadgeID]

    var didLevelUp: Bool {
        newLevel > previousLevel
    }
}

final class GamificationService {
    static let shared = GamificationService()

    private init() {}

    func syncDailyStreak(for profile: UserProfile) -> UserProfile {
        var updated = profile
        let today = AuthService.todayDateString()
        guard updated.lastActiveDateString != today else { return updated }

        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM-dd"

        if let lastDate = formatter.date(from: updated.lastActiveDateString),
           let todayDate = formatter.date(from: today) {
            let daysBetween = Calendar.current.dateComponents([.day], from: lastDate, to: todayDate).day ?? 0
            if daysBetween == 1 {
                updated.streakDays += 1
            } else if daysBetween > 1 {
                if updated.streakFreezes > 0 {
                    updated.streakFreezes -= 1
                } else {
                    updated.streakDays = 1
                }
            }
        }
        updated.lastActiveDateString = today
        return updated
    }

    func calculateXP(correctCount: Int, totalCount: Int, maxCombo: Int, isLiveChallenge: Bool, streakDays: Int) -> Int {
        let baseXP = correctCount * 15
        let comboBonus = maxCombo >= 3 ? maxCombo * 5 : 0
        let perfectBonus = (totalCount > 0 && correctCount == totalCount) ? 30 : 0
        let apiBonus = isLiveChallenge ? 20 : 0
        let streakBonus = min(streakDays * 2, 20)
        return max(10, baseXP + comboBonus + perfectBonus + apiBonus + streakBonus)
    }

    func applyQuizCompletion(
        result: TestResult,
        isLiveChallenge: Bool,
        totalCompletedQuizzes: Int
    ) -> QuizRewardOutcome {
        guard var user = AuthService.shared.currentUser else {
            return QuizRewardOutcome(xpEarned: result.xpEarned, previousLevel: 1, newLevel: 1, newlyUnlockedBadges: [])
        }

        let previousLevel = user.level
        user = syncDailyStreak(for: user)
        user.xp += result.xpEarned

        var unlockedNow: [BadgeID] = []

        func unlock(_ badge: BadgeID) {
            if !user.hasUnlocked(badge) {
                user.unlockedBadgeIds.append(badge.rawValue)
                user.xp += badge.bonusXP
                unlockedNow.append(badge)
            }
        }

        if totalCompletedQuizzes >= 1 {
            unlock(.firstSteps)
        }
        if totalCompletedQuizzes >= 5 {
            unlock(.fiveQuizzes)
        }
        if result.totalQuestions > 0 && result.correctAnswers == result.totalQuestions && result.unanswered == 0 {
            unlock(.perfectionist)
        }
        if result.maxCombo >= 3 {
            unlock(.comboMaster)
        }
        if isLiveChallenge {
            unlock(.apiExplorer)
        }
        if user.streakDays >= 3 {
            unlock(.streakThree)
        }

        // Award a streak freeze every time the player levels up
        if user.level > previousLevel {
            user.streakFreezes = min(3, user.streakFreezes + 1)
        }

        AuthService.shared.updateCurrentUser(user)

        return QuizRewardOutcome(
            xpEarned: result.xpEarned,
            previousLevel: previousLevel,
            newLevel: user.level,
            newlyUnlockedBadges: unlockedNow
        )
    }

    func markLessonCompleted(for category: QuizCategory) -> BadgeID? {
        guard var user = AuthService.shared.currentUser else { return nil }
        var awardedBadge: BadgeID?

        if !user.watchedLessonCategories.contains(category.rawValue) {
            user.watchedLessonCategories.append(category.rawValue)
            user.xp += 15
        }
        if !user.hasUnlocked(.scholar) {
            user.unlockedBadgeIds.append(BadgeID.scholar.rawValue)
            user.xp += BadgeID.scholar.bonusXP
            awardedBadge = .scholar
        }
        AuthService.shared.updateCurrentUser(user)
        return awardedBadge
    }

    func checkInStudySpot(_ spot: StudySpot) -> (xpAwarded: Int, unlockedBadge: BadgeID?) {
        guard var user = AuthService.shared.currentUser else { return (0, nil) }
        guard !user.checkedInStudySpots.contains(spot.id) else { return (0, nil) }

        user.checkedInStudySpots.append(spot.id)
        user.xp += spot.bonusXP

        var unlockedBadge: BadgeID?
        if !user.hasUnlocked(.studySpotter) {
            user.unlockedBadgeIds.append(BadgeID.studySpotter.rawValue)
            user.xp += BadgeID.studySpotter.bonusXP
            unlockedBadge = .studySpotter
        }

        AuthService.shared.updateCurrentUser(user)
        return (spot.bonusXP, unlockedBadge)
    }

    func recommendedWeakCategory(from results: [TestResult]) -> (category: QuizCategory, averageScore: Double?) {
        let coreCategories = QuizCategory.allCases.filter { $0 != .quickQuiz }
        var unattempted: [QuizCategory] = []
        var scored: [(QuizCategory, Double)] = []

        for category in coreCategories {
            let matching = results.filter { $0.category == category }
            if matching.isEmpty {
                unattempted.append(category)
            } else {
                let avg = matching.reduce(0.0) { $0 + $1.scorePercentage } / Double(matching.count)
                scored.append((category, avg))
            }
        }

        if let weakest = scored.min(by: { $0.1 < $1.1 }), weakest.1 < 80.0 {
            return (weakest.0, weakest.1)
        }
        if let firstNew = unattempted.first {
            return (firstNew, nil)
        }
        if let lowest = scored.min(by: { $0.1 < $1.1 }) {
            return (lowest.0, lowest.1)
        }
        return (.iosSwift, nil)
    }

    func buildLeaderboard(for currentUser: UserProfile?) -> [LeaderboardEntry] {
        var rawEntries: [(String, Int, Int, Bool, Bool)] = [
            ("Aarav S. (Sample)", 620, 6, false, true),
            ("Maya K. (Sample)", 475, 4, false, true),
            ("Rohan V. (Sample)", 310, 3, false, true),
            ("Elena P. (Sample)", 195, 2, false, true),
            ("Liam T. (Sample)", 90, 1, false, true)
        ]

        if let user = currentUser {
            rawEntries.append((user.displayName + " (You)", user.xp, user.streakDays, true, false))
        }

        rawEntries.sort { $0.1 > $1.1 }

        return rawEntries.enumerated().map { index, item in
            LeaderboardEntry(
                rank: index + 1,
                displayName: item.0,
                level: max(1, (item.1 / UserProfile.xpPerLevel) + 1),
                xp: item.1,
                streakDays: item.2,
                isCurrentUser: item.3,
                isSampleData: item.4
            )
        }
    }
}

