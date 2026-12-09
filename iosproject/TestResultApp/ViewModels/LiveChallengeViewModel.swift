import Foundation

enum LiveChallengeState {
    case idle
    case loading
    case loaded([Question])
    case error(String)
}

final class LiveChallengeViewModel {
    private(set) var state: LiveChallengeState = .idle
    private(set) var leaderboard: [LeaderboardEntry] = []

    func refreshLeaderboard() {
        leaderboard = GamificationService.shared.buildLeaderboard(for: AuthService.shared.currentUser)
    }

    @MainActor
    func fetchLiveTrivia(onStateChange: @escaping (LiveChallengeState) -> Void) async {
        state = .loading
        onStateChange(state)

        do {
            let questions = try await TriviaAPIService.shared.fetchLiveQuestions()
            state = .loaded(questions)
            onStateChange(state)
        } catch {
            state = .error(error.localizedDescription)
            onStateChange(state)
        }
    }

    func offlineFallbackQuestions() -> [Question] {
        QuestionBank.shared.questions(for: .generalTech, count: 5, shuffle: true)
    }
}

