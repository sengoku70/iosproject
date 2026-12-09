import Foundation

final class QuizViewModel {
    private(set) var category: QuizCategory = .quickQuiz
    private(set) var questions: [Question] = []
    private(set) var currentIndex: Int = 0
    private(set) var userAnswers: [Int: Int] = [:]
    private(set) var isLiveChallenge: Bool = false
    private(set) var isBlitzMode: Bool = false
    private(set) var heartsRemaining: Int = 3

    // Combo & scoring
    private(set) var currentCombo: Int = 0
    private(set) var maxCombo: Int = 0
    private(set) var hasEvaluatedCurrentQuestion: Bool = false

    // Timer
    private(set) var isTimed: Bool = false
    private(set) var timeRemaining: Int = 0
    private var timer: Timer?
    private var startTime = Date()

    var onTimerTick: ((Int) -> Void)?
    var onTimeExpired: (() -> Void)?

    deinit {
        stopTimer()
    }

    func configureLocalQuiz(
        category: QuizCategory,
        questionCount: Int = 5,
        difficulty: Difficulty? = nil,
        timeLimitMinutes: Int? = 3,
        blitzMode: Bool = false
    ) {
        let loaded = QuestionBank.shared.questions(for: category, count: questionCount, difficulty: difficulty, shuffle: true)
        configure(questions: loaded, category: category, isLiveChallenge: false, timeLimitMinutes: timeLimitMinutes, blitzMode: blitzMode)
    }

    func configureLiveQuiz(questions: [Question]) {
        configure(questions: questions, category: .generalTech, isLiveChallenge: true, timeLimitMinutes: 3, blitzMode: false)
    }

    private func configure(
        questions: [Question],
        category: QuizCategory,
        isLiveChallenge: Bool,
        timeLimitMinutes: Int?,
        blitzMode: Bool
    ) {
        stopTimer()
        self.category = category
        self.questions = questions
        self.currentIndex = 0
        self.userAnswers = [:]
        self.isLiveChallenge = isLiveChallenge
        self.isBlitzMode = blitzMode
        self.heartsRemaining = 3
        self.currentCombo = 0
        self.maxCombo = 0
        self.hasEvaluatedCurrentQuestion = false
        self.startTime = Date()

        if let minutes = timeLimitMinutes, minutes > 0 {
            self.isTimed = true
            self.timeRemaining = minutes * 60
            startTimer()
        } else {
            self.isTimed = false
            self.timeRemaining = 0
        }
    }

    var currentQuestion: Question? {
        guard currentIndex >= 0, currentIndex < questions.count else { return nil }
        return questions[currentIndex]
    }

    var progress: Float {
        guard !questions.isEmpty else { return 0 }
        return Float(currentIndex + 1) / Float(questions.count)
    }

    var isLastQuestion: Bool {
        currentIndex >= questions.count - 1
    }

    var comboLabelText: String {
        if currentCombo >= 5 {
            return "🔥 \(currentCombo)x Combo (2.0x Bonus!)"
        } else if currentCombo >= 3 {
            return "⚡ \(currentCombo)x Combo (1.5x Bonus!)"
        } else if currentCombo > 0 {
            return "Combo: \(currentCombo)x"
        }
        return "Build a streak!"
    }

    /// Evaluates selected answer immediately for instant learning feedback.
    @discardableResult
    func submitSelection(_ optionIndex: Int) -> (isCorrect: Bool, outOfHearts: Bool)? {
        guard !hasEvaluatedCurrentQuestion, let question = currentQuestion else { return nil }

        hasEvaluatedCurrentQuestion = true
        userAnswers[currentIndex] = optionIndex
        let isCorrect = optionIndex == question.correctAnswerIndex

        if isCorrect {
            currentCombo += 1
            maxCombo = max(maxCombo, currentCombo)
            SoundFeedbackService.shared.playCorrect()
        } else {
            currentCombo = 0
            if isBlitzMode {
                heartsRemaining = max(0, heartsRemaining - 1)
            }
            SoundFeedbackService.shared.playIncorrect()
        }

        let outOfHearts = isBlitzMode && heartsRemaining == 0
        return (isCorrect, outOfHearts)
    }

    func advanceToNextQuestion() -> Bool {
        guard currentIndex < questions.count - 1 else { return false }
        currentIndex += 1
        hasEvaluatedCurrentQuestion = false
        return true
    }

    func finalizeQuiz() -> (result: TestResult, outcome: QuizRewardOutcome) {
        stopTimer()

        let total = questions.count
        var correct = 0
        var incorrect = 0
        var unanswered = 0

        for (index, question) in questions.enumerated() {
            if let chosen = userAnswers[index] {
                if chosen == question.correctAnswerIndex {
                    correct += 1
                } else {
                    incorrect += 1
                }
            } else {
                unanswered += 1
            }
        }

        let scorePercent = total > 0 ? (Double(correct) / Double(total)) * 100.0 : 0.0
        let elapsed = max(1, Int(Date().timeIntervalSince(startTime)))
        let streakDays = AuthService.shared.currentUser?.streakDays ?? 1

        let xpEarned = GamificationService.shared.calculateXP(
            correctCount: correct,
            totalCount: total,
            maxCombo: maxCombo,
            isLiveChallenge: isLiveChallenge,
            streakDays: streakDays
        )

        let title = isLiveChallenge ? "Live Web Trivia" : (isBlitzMode ? "Blitz: \(category.title)" : category.title)
        let result = TestResult(
            category: category,
            categoryTitle: title,
            date: Date(),
            totalQuestions: total,
            correctAnswers: correct,
            incorrectAnswers: incorrect,
            unanswered: unanswered,
            scorePercentage: scorePercent,
            timeTakenSeconds: elapsed,
            xpEarned: xpEarned,
            maxCombo: maxCombo,
            userAnswers: userAnswers,
            questions: questions
        )

        HistoryStorage.shared.save(result: result)
        let outcome = GamificationService.shared.applyQuizCompletion(
            result: result,
            isLiveChallenge: isLiveChallenge,
            totalCompletedQuizzes: HistoryStorage.shared.totalTestsTaken
        )
        NotificationCenter.default.post(name: .userProfileDidChange, object: nil)
        return (result, outcome)
    }

    // MARK: - Timer
    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.timeRemaining > 1 {
                self.timeRemaining -= 1
                self.onTimerTick?(self.timeRemaining)
            } else {
                self.timeRemaining = 0
                self.stopTimer()
                self.onTimeExpired?()
            }
        }
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    func formattedTimeRemaining() -> String {
        let mins = timeRemaining / 60
        let secs = timeRemaining % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
