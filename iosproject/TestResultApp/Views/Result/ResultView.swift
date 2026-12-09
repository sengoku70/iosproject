import SwiftUI

struct ResultView: View {
    let result: TestResult
    var onRetake: (() -> Void)? = nil
    var onDone: (() -> Void)? = nil
    
    @State private var showingReviewSheet: Bool = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header celebration badge
                    VStack(spacing: 8) {
                        Image(systemName: result.grade.iconName)
                            .font(.system(size: 40))
                            .foregroundColor(result.grade.color)
                            .padding()
                            .background(result.grade.color.opacity(0.15))
                            .clipShape(Circle())
                        
                        Text(result.grade.title)
                            .font(.system(.title, design: .rounded, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text(result.grade.subtitle)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .padding(.top, 8)
                    
                    // Circular score ring
                    CircularScoreRing(
                        percentage: result.scorePercentage,
                        grade: result.grade,
                        lineWidth: 18,
                        size: 190
                    )
                    .padding(.vertical, 8)
                    
                    // Breakdown progress bar
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Performance Breakdown")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)
                        
                        ScoreBreakdownBar(
                            correct: result.correctAnswers,
                            incorrect: result.incorrectAnswers,
                            unanswered: result.unanswered,
                            total: result.totalQuestions
                        )
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    // Metric cards grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        StatCard(
                            title: "Score",
                            value: "\(result.correctAnswers) / \(result.totalQuestions)",
                            subtitle: "Correct answers",
                            icon: "checkmark.circle.fill",
                            color: .green
                        )
                        
                        StatCard(
                            title: "Accuracy",
                            value: "\(Int(result.scorePercentage.rounded()))%",
                            subtitle: result.isPassed ? "Passing" : "Below 60%",
                            icon: "percent",
                            color: result.isPassed ? .blue : .red
                        )
                        
                        StatCard(
                            title: "Time Taken",
                            value: result.formattedDuration,
                            subtitle: "Total duration",
                            icon: "clock.fill",
                            color: .purple
                        )
                        
                        StatCard(
                            title: "Status",
                            value: result.isPassed ? "PASSED" : "RETAKE",
                            subtitle: result.categoryTitle,
                            icon: result.isPassed ? "shield.fill" : "exclamationmark.circle.fill",
                            color: result.isPassed ? .green : .orange
                        )
                    }
                    .padding(.horizontal)
                    
                    // Action Buttons
                    VStack(spacing: 12) {
                        // Review Answers button
                        Button {
                            showingReviewSheet = true
                        } label: {
                            HStack {
                                Image(systemName: "list.bullet.rectangle.portrait")
                                Text("Review Answers & Explanations")
                                    .font(.headline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.blue)
                            .cornerRadius(16)
                            .shadow(color: Color.blue.opacity(0.3), radius: 6, x: 0, y: 3)
                        }
                        
                        // Retake Test button
                        if let retake = onRetake {
                            Button(action: retake) {
                                HStack {
                                    Image(systemName: "arrow.clockwise")
                                    Text("Retake Test")
                                        .font(.headline)
                                }
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color(.secondarySystemGroupedBackground))
                                .cornerRadius(16)
                            }
                        }
                        
                        // ShareLink
                        ShareLink(item: result.shareableSummary) {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share Result")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .foregroundColor(.secondary)
                            .padding(.vertical, 8)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Test Results")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        if let doneAction = onDone {
                            doneAction()
                        } else {
                            dismiss()
                        }
                    }
                    .font(.body.weight(.bold))
                }
            }
            .sheet(isPresented: $showingReviewSheet) {
                ReviewAnswersView(result: result)
            }
        }
    }
}
