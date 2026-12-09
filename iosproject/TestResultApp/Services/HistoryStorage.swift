import SwiftUI

final class HistoryStorage: ObservableObject {
    static let shared = HistoryStorage()
    
    private let userDefaultsKey = "saved_quiz_test_results"
    
    @Published private(set) var results: [TestResult] = []
    
    init() {
        loadResults()
    }
    
    func save(result: TestResult) {
        results.insert(result, at: 0)
        persist()
    }
    
    func delete(at offsets: IndexSet) {
        results.remove(atOffsets: offsets)
        persist()
    }
    
    func delete(id: UUID) {
        results.removeAll { $0.id == id }
        persist()
    }
    
    func clearAll() {
        results.removeAll()
        persist()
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
    
    var totalQuestionsAnswered: Int {
        results.reduce(0) { $0 + $1.totalQuestions }
    }
    
    var passCount: Int {
        results.filter(\.isPassed).count
    }
    
    var passRatePercentage: Double {
        guard !results.isEmpty else { return 0.0 }
        return (Double(passCount) / Double(results.count)) * 100.0
    }
    
    func averageScore(for category: QuizCategory) -> Double {
        let matching = results.filter { $0.category == category }
        guard !matching.isEmpty else { return 0.0 }
        let total = matching.reduce(0.0) { $0 + $1.scorePercentage }
        return total / Double(matching.count)
    }
    
    // MARK: - Persistence
    private func persist() {
        do {
            let data = try JSONEncoder().encode(results)
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        } catch {
            print("Failed to encode quiz results: \(error)")
        }
    }
    
    private func loadResults() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey) else {
            return
        }
        do {
            let decoded = try JSONDecoder().decode([TestResult].self, from: data)
            self.results = decoded
        } catch {
            print("Failed to decode quiz results: \(error)")
        }
    }
}
