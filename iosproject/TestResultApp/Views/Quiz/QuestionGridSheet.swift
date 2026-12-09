import SwiftUI

struct QuestionGridSheet: View {
    @ObservedObject var viewModel: QuizViewModel
    let onSubmit: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    private let columns = [
        GridItem(.adaptive(minimum: 55, maximum: 65), spacing: 12)
    ]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Legend
                HStack(spacing: 16) {
                    LegendItem(color: .green, label: "Answered")
                    LegendItem(color: .orange, label: "Flagged")
                    LegendItem(color: .secondary.opacity(0.4), label: "Skipped")
                }
                .padding(.top, 8)
                
                // Question grid
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(0..<viewModel.questions.count, id: \.self) { index in
                            let isCurrent = viewModel.currentIndex == index
                            let isAnswered = viewModel.isAnswered(index: index)
                            let isFlagged = viewModel.isFlagged(index: index)
                            
                            Button {
                                viewModel.jumpToQuestion(index: index)
                                dismiss()
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(
                                            isAnswered
                                            ? Color.green.opacity(0.18)
                                            : Color(.secondarySystemGroupedBackground)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(
                                                    isCurrent
                                                    ? Color.blue
                                                    : (isAnswered ? Color.green : Color.secondary.opacity(0.3)),
                                                    lineWidth: isCurrent ? 2.5 : 1
                                                )
                                        )
                                        .frame(height: 52)
                                    
                                    VStack(spacing: 2) {
                                        Text("\(index + 1)")
                                            .font(.system(.subheadline, design: .rounded, weight: .bold))
                                            .foregroundColor(isAnswered ? .green : .primary)
                                        
                                        if isFlagged {
                                            Image(systemName: "flag.fill")
                                                .font(.system(size: 9))
                                                .foregroundColor(.orange)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
                
                // Unanswered warning if any
                let unansweredCount = viewModel.questions.count - viewModel.answeredCount
                if unansweredCount > 0 {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text("\(unansweredCount) question\(unansweredCount > 1 ? "s" : "") left unanswered")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Submit Button
                Button {
                    dismiss()
                    onSubmit()
                } label: {
                    Text("Submit Test Now")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.blue)
                        .cornerRadius(14)
                }
                .padding(.horizontal)
                .padding(.bottom, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Questions Overview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

private struct LegendItem: View {
    let color: Color
    let label: String
    
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 10, height: 10)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}
