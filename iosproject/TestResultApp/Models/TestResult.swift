import UIKit

enum Grade: String, Codable {
    case aPlus = "A+"
    case a = "A"
    case b = "B"
    case c = "C"
    case f = "F"

    var title: String {
        switch self {
        case .aPlus: return "Outstanding!"
        case .a: return "Excellent Job!"
        case .b: return "Good Effort!"
        case .c: return "Passed!"
        case .f: return "Keep Practicing!"
        }
    }

    var subtitle: String {
        switch self {
        case .aPlus: return "Flawless demonstration of concepts."
        case .a: return "You have a solid command of this material."
        case .b: return "Good performance with slight room for growth."
        case .c: return "Passed the benchmark. Review your incorrect answers."
        case .f: return "Don't worry! Review the detailed answers and try again."
        }
    }

    var color: UIColor {
        switch self {
        case .aPlus: return .systemYellow
        case .a: return .systemGreen
        case .b: return .systemBlue
        case .c: return .systemOrange
        case .f: return .systemRed
        }
    }

    var iconName: String {
        switch self {
        case .aPlus: return "trophy.fill"
        case .a: return "star.fill"
        case .b: return "hand.thumbsup.fill"
        case .c: return "checkmark.seal.fill"
        case .f: return "arrow.counterclockwise.circle.fill"
        }
    }
}

struct TestResult: Identifiable, Codable {
    let id: UUID
    let category: QuizCategory
    let categoryTitle: String
    let date: Date
    let totalQuestions: Int
    let correctAnswers: Int
    let incorrectAnswers: Int
    let unanswered: Int
    let scorePercentage: Double
    let timeTakenSeconds: Int
    let xpEarned: Int
    let maxCombo: Int
    let userAnswers: [Int: Int]
    let questions: [Question]

    init(
        id: UUID = UUID(),
        category: QuizCategory,
        categoryTitle: String,
        date: Date = Date(),
        totalQuestions: Int,
        correctAnswers: Int,
        incorrectAnswers: Int,
        unanswered: Int,
        scorePercentage: Double,
        timeTakenSeconds: Int,
        xpEarned: Int = 0,
        maxCombo: Int = 0,
        userAnswers: [Int: Int],
        questions: [Question]
    ) {
        self.id = id
        self.category = category
        self.categoryTitle = categoryTitle
        self.date = date
        self.totalQuestions = totalQuestions
        self.correctAnswers = correctAnswers
        self.incorrectAnswers = incorrectAnswers
        self.unanswered = unanswered
        self.scorePercentage = scorePercentage
        self.timeTakenSeconds = timeTakenSeconds
        self.xpEarned = xpEarned
        self.maxCombo = maxCombo
        self.userAnswers = userAnswers
        self.questions = questions
    }

    var grade: Grade {
        if scorePercentage >= 95.0 { return .aPlus }
        if scorePercentage >= 80.0 { return .a }
        if scorePercentage >= 70.0 { return .b }
        if scorePercentage >= 60.0 { return .c }
        return .f
    }

    var isPassed: Bool {
        scorePercentage >= 60.0
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    var formattedDuration: String {
        let minutes = timeTakenSeconds / 60
        let seconds = timeTakenSeconds % 60
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }

    var shareableSummary: String {
        """
        QuizPulse Result: \(categoryTitle)
        Score: \(Int(scorePercentage.rounded()))% (\(correctAnswers)/\(totalQuestions))
        Grade: \(grade.rawValue) - \(grade.title)
        XP Earned: +\(xpEarned) XP | Best Combo: \(maxCombo)x
        Time: \(formattedDuration)
        """
    }
}
