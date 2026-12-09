import Foundation

struct Question: Identifiable, Codable, Hashable {
    let id: UUID
    let text: String
    let options: [String]
    let correctAnswerIndex: Int
    let explanation: String
    let category: QuizCategory
    let difficulty: Difficulty
    let hint: String
    
    init(
        id: UUID = UUID(),
        text: String,
        options: [String],
        correctAnswerIndex: Int,
        explanation: String,
        category: QuizCategory,
        difficulty: Difficulty = .medium,
        hint: String = ""
    ) {
        self.id = id
        self.text = text
        self.options = options
        self.correctAnswerIndex = correctAnswerIndex
        self.explanation = explanation
        self.category = category
        self.difficulty = difficulty
        self.hint = hint
    }
}
