import SwiftUI
import Combine

@MainActor
final class QuizViewModel: ObservableObject {
    @Published var activeCategory: QuizCategory?
    @Published var questions: [Question] = []
    @Published var currentIndex: Int = 0
    @Published var userAnswers: [Int: Int] = [:] // Question Index -> Chosen Option Index
    @Published var flaggedQuestions: Set<Int> = []
    
    // Timer state
    @Published var timeRemaining: Int = 0
    @Published var totalQuizSeconds: Int = 0
    @Published var isTimed: Bool = false
    @Published var isTimerRunning: Bool = false
    
    // Presentation state
    @Published var isQuizActive: Bool = false
    @Published var showingResults: Bool = false
    @Published var showingOverviewSheet: Bool = false
    @Published var showingExitAlert: Bool = false
    @Published var showingSubmitAlert: Bool = false
    @Published var showingHintAlert: Bool = false
    @Published var activeResult: TestResult?
    
    private var timerTask: Task<Void, Never>?
    private var startTime: Date = Date()
    
    // MARK: - Quiz Control
    func startQuiz(
        category: QuizCategory,
        questionCount: Int = 5,
        timeLimitMinutes: Int? = 3
    ) {
        let loaded = QuestionBank.shared.questions(for: category, count: questionCount, shuffle: true)
        guard !loaded.isEmpty else { return }
        
        self.activeCategory = category
        self.questions = loaded
        self.currentIndex = 0
        self.userAnswers = [:]
        self.flaggedQuestions = []
        self.startTime = Date()
        self.showingResults = false
        self.activeResult = nil
        
        if let minutes = timeLimitMinutes, minutes > 0 {
            self.isTimed = true
            self.totalQuizSeconds = minutes * 60
            self.timeRemaining = self.totalQuizSeconds
            self.isTimerRunning = true
            startTimer()
        } else {
            self.isTimed = false
            self.totalQuizSeconds = 0
            self.timeRemaining = 0
            self.isTimerRunning = false
            stopTimer()
        }
        
        self.isQuizActive = true
    }
    
    func selectOption(_ optionIndex: Int) {
        userAnswers[currentIndex] = optionIndex
    }
    
    func toggleFlag() {
        if flaggedQuestions.contains(currentIndex) {
            flaggedQuestions.remove(currentIndex)
        } else {
            flaggedQuestions.insert(currentIndex)
        }
    }
    
    func isFlagged(index: Int) -> Bool {
        flaggedQuestions.contains(index)
    }
    
    func isAnswered(index: Int) -> Bool {
        userAnswers[index] != nil
    }
    
    func nextQuestion() {
        if currentIndex < questions.count - 1 {
            currentIndex += 1
        } else {
            showingSubmitAlert = true
        }
    }
    
    func previousQuestion() {
        if currentIndex > 0 {
            currentIndex -= 1
        }
    }
    
    func jumpToQuestion(index: Int) {
        guard index >= 0 && index < questions.count else { return }
        currentIndex = index
        showingOverviewSheet = false
    }
    
    func submitQuiz() {
        stopTimer()
        
        let total = questions.count
        var correct = 0
        var incorrect = 0
        var unanswered = 0
        
        for (idx, question) in questions.enumerated() {
            if let selected = userAnswers[idx] {
                if selected == question.correctAnswerIndex {
                    correct += 1
                } else {
                    incorrect += 1
                }
            } else {
                unanswered += 1
            }
        }
        
        let scorePercent = total > 0 ? (Double(correct) / Double(total)) * 100.0 : 0.0
        let elapsed = Int(Date().timeIntervalSince(startTime))
        
        let result = TestResult(
            category: activeCategory ?? .quickQuiz,
            categoryTitle: activeCategory?.title ?? "Test Assessment",
            date: Date(),
            totalQuestions: total,
            correctAnswers: correct,
            incorrectAnswers: incorrect,
            unanswered: unanswered,
            scorePercentage: scorePercent,
            timeTakenSeconds: elapsed,
            userAnswers: userAnswers,
            questions: questions
        )
        
        HistoryStorage.shared.save(result: result)
        
        self.activeResult = result
        self.showingResults = true
    }
    
    func retakeCurrentTest() {
        guard let category = activeCategory else { return }
        startQuiz(
            category: category,
            questionCount: questions.count,
            timeLimitMinutes: isTimed ? (totalQuizSeconds / 60) : nil
        )
    }
    
    func exitQuiz() {
        stopTimer()
        isQuizActive = false
        showingResults = false
        activeResult = nil
        questions = []
        userAnswers = [:]
    }
    
    // MARK: - Timer
    private func startTimer() {
        stopTimer()
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard let self = self else { return }
                if self.timeRemaining > 1 {
                    self.timeRemaining -= 1
                } else {
                    self.timeRemaining = 0
                    self.submitQuiz()
                    break
                }
            }
        }
    }
    
    private func stopTimer() {
        timerTask?.cancel()
        timerTask = nil
        isTimerRunning = false
    }
    
    // MARK: - Helpers
    var currentQuestion: Question? {
        guard currentIndex >= 0 && currentIndex < questions.count else { return nil }
        return questions[currentIndex]
    }
    
    var progress: Double {
        guard !questions.isEmpty else { return 0.0 }
        return Double(currentIndex + 1) / Double(questions.count)
    }
    
    var answeredCount: Int {
        userAnswers.keys.count
    }
    
    var formattedRemainingTime: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
