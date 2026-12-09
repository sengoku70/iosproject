import SwiftUI

enum ReviewFilter: String, CaseIterable {
    case all = "All"
    case incorrect = "Incorrect"
    case correct = "Correct"
}

struct ReviewAnswersView: View {
    let result: TestResult
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFilter: ReviewFilter = .all
    
    private var filteredIndices: [Int] {
        result.questions.indices.filter { idx in
            let question = result.questions[idx]
            let chosen = result.userAnswers[idx]
            let isCorrect = chosen == question.correctAnswerIndex
            
            switch selectedFilter {
            case .all:
                return true
            case .incorrect:
                return !isCorrect
            case .correct:
                return isCorrect
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filter Picker
                Picker("Filter", selection: $selectedFilter) {
                    Text("All (\(result.totalQuestions))").tag(ReviewFilter.all)
                    Text("Incorrect (\(result.incorrectAnswers + result.unanswered))").tag(ReviewFilter.incorrect)
                    Text("Correct (\(result.correctAnswers))").tag(ReviewFilter.correct)
                }
                .pickerStyle(.segmented)
                .padding()
                .background(Color(.systemGroupedBackground))
                
                // Questions List
                if filteredIndices.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 48))
                            .foregroundColor(.green)
                        Text("No questions in this filter")
                            .font(.headline)
                        Text("You answered all questions correctly in this category!")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(filteredIndices, id: \.self) { idx in
                                let question = result.questions[idx]
                                let chosenIndex = result.userAnswers[idx]
                                let isCorrect = chosenIndex == question.correctAnswerIndex
                                let isSkipped = chosenIndex == nil
                                
                                ReviewQuestionCard(
                                    questionNumber: idx + 1,
                                    question: question,
                                    chosenIndex: chosenIndex,
                                    isCorrect: isCorrect,
                                    isSkipped: isSkipped
                                )
                            }
                        }
                        .padding()
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Answer Review")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct ReviewQuestionCard: View {
    let questionNumber: Int
    let question: Question
    let chosenIndex: Int?
    let isCorrect: Bool
    let isSkipped: Bool
    
    @State private var isExpanded: Bool = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header status
            HStack {
                Text("Question \(questionNumber)")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if isCorrect {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Correct")
                    }
                    .font(.caption.weight(.bold))
                    .foregroundColor(.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.12))
                    .clipShape(Capsule())
                } else if isSkipped {
                    HStack(spacing: 4) {
                        Image(systemName: "minus.circle.fill")
                        Text("Skipped")
                    }
                    .font(.caption.weight(.bold))
                    .foregroundColor(.orange)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.12))
                    .clipShape(Capsule())
                } else {
                    HStack(spacing: 4) {
                        Image(systemName: "xmark.circle.fill")
                        Text("Incorrect")
                    }
                    .font(.caption.weight(.bold))
                    .foregroundColor(.red)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.red.opacity(0.12))
                    .clipShape(Capsule())
                }
            }
            
            // Question Prompt
            Text(question.text)
                .font(.body.weight(.semibold))
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)
            
            // Options Review
            VStack(spacing: 8) {
                ForEach(0..<question.options.count, id: \.self) { optIdx in
                    let isRightAnswer = optIdx == question.correctAnswerIndex
                    let isUserChoice = chosenIndex == optIdx
                    
                    HStack(alignment: .top, spacing: 10) {
                        // Icon indicator
                        if isRightAnswer {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        } else if isUserChoice && !isRightAnswer {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                        } else {
                            Circle()
                                .stroke(Color.secondary.opacity(0.3), lineWidth: 1.5)
                                .frame(width: 18, height: 18)
                                .padding(.top, 1)
                        }
                        
                        Text(question.options[optIdx])
                            .font(.subheadline)
                            .foregroundColor(
                                isRightAnswer ? .green : (isUserChoice ? .red : .primary)
                            )
                        
                        Spacer()
                        
                        if isRightAnswer {
                            Text("Correct")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(.green)
                        } else if isUserChoice {
                            Text("Your Answer")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(.red)
                        }
                    }
                    .padding(10)
                    .background(
                        isRightAnswer
                        ? Color.green.opacity(0.1)
                        : (isUserChoice ? Color.red.opacity(0.1) : Color(.tertiarySystemGroupedBackground))
                    )
                    .cornerRadius(10)
                }
            }
            
            // Explanation Section
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.blue)
                    Text("Explanation")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.blue)
                }
                
                Text(question.explanation)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.blue.opacity(0.06))
            .cornerRadius(12)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
    }
}
