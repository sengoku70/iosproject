import Foundation

final class TopicsViewModel {
    var selectedDifficultyFilter: Difficulty?

    var numberOfSections: Int {
        QuizCategorySection.allCases.count
    }

    func section(at index: Int) -> QuizCategorySection? {
        QuizCategorySection(rawValue: index)
    }

    func categories(in sectionIndex: Int) -> [QuizCategory] {
        guard let section = section(at: sectionIndex) else { return [] }
        return QuizCategory.categories(in: section)
    }

    func masteryProgress(for category: QuizCategory) -> Float {
        let avg = HistoryStorage.shared.averageScore(for: category)
        return Float(min(max(avg / 100.0, 0.0), 1.0))
    }

    func statusText(for category: QuizCategory) -> String {
        let attempts = HistoryStorage.shared.attemptsCount(for: category)
        let count = QuestionBank.shared.count(for: category)
        if attempts == 0 {
            return "\(count) Qs • New"
        }
        let avg = Int(HistoryStorage.shared.averageScore(for: category).rounded())
        return "\(count) Qs • Avg \(avg)% (\(attempts)x)"
    }
}

