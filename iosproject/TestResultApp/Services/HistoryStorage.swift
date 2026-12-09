import Foundation

extension Notification.Name {
    static let historyDidChange = Notification.Name("QuizPulseHistoryDidChange")
    static let userProfileDidChange = Notification.Name("QuizPulseUserProfileDidChange")
}

final class HistoryStorage {
    static let shared = HistoryStorage()

    private(set) var results: [TestResult] = []

    private init() {
        reloadForCurrentUser()
    }

    private var activeUsername: String {
        AuthService.shared.currentUser?.username ?? "guest_learner"
    }

    func reloadForCurrentUser() {
        results = SQLiteManager.shared.fetchResults(for: activeUsername)
        NotificationCenter.default.post(name: .historyDidChange, object: nil)
    }

    func save(result: TestResult) {
        results.insert(result, at: 0)
        SQLiteManager.shared.saveResult(result, for: activeUsername)
        NotificationCenter.default.post(name: .historyDidChange, object: nil)
    }

    func delete(id: UUID) {
        results.removeAll { $0.id == id }
        SQLiteManager.shared.deleteResult(id: id, for: activeUsername)
        NotificationCenter.default.post(name: .historyDidChange, object: nil)
    }

    func clearAll() {
        results.removeAll()
        SQLiteManager.shared.clearResults(for: activeUsername)
        NotificationCenter.default.post(name: .historyDidChange, object: nil)
    }

    // MARK: - Computed Analytics
    var totalTestsTaken: Int {
        results.count
    }

    var averageScore: Double {
        guard !results.isEmpty else { return 0.0 }
        let total = results.reduce(0.0) { $0 + $1.scorePercentage }
        return total / Double(results.count)
    }

    var bestScore: Double {
        results.map(\.scorePercentage).max() ?? 0.0
    }

    var passRatePercentage: Double {
        guard !results.isEmpty else { return 0.0 }
        let passed = results.filter(\.isPassed).count
        return (Double(passed) / Double(results.count)) * 100.0
    }

    func averageScore(for category: QuizCategory) -> Double {
        let matching = results.filter { $0.category == category }
        guard !matching.isEmpty else { return 0.0 }
        let total = matching.reduce(0.0) { $0 + $1.scorePercentage }
        return total / Double(matching.count)
    }

    func attemptsCount(for category: QuizCategory) -> Int {
        results.filter { $0.category == category }.count
    }
}
