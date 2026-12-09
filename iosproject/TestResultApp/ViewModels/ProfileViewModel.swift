import Foundation

final class ProfileViewModel {
    var user: UserProfile? {
        AuthService.shared.currentUser
    }

    var allBadges: [BadgeID] {
        BadgeID.allCases
    }

    var historyResults: [TestResult] {
        HistoryStorage.shared.results
    }

    var statsSummary: String {
        let total = HistoryStorage.shared.totalTestsTaken
        let avg = Int(HistoryStorage.shared.averageScore.rounded())
        let passRate = Int(HistoryStorage.shared.passRatePercentage.rounded())
        return "Quizzes: \(total)  •  Avg: \(avg)%  •  Pass Rate: \(passRate)%"
    }

    func setSoundEnabled(_ enabled: Bool) {
        guard var current = AuthService.shared.currentUser else { return }
        current.soundEnabled = enabled
        AuthService.shared.updateCurrentUser(current)
    }

    func deleteHistory(at index: Int) {
        guard index >= 0, index < historyResults.count else { return }
        let id = historyResults[index].id
        HistoryStorage.shared.delete(id: id)
    }

    func logout() {
        AuthService.shared.logout()
    }
}

