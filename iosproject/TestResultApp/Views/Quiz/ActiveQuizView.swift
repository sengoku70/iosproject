import SwiftUI

struct ActiveQuizView: View {
    @ObservedObject var viewModel: QuizViewModel
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Top Progress Bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color(.tertiarySystemFill))
                            .frame(height: 6)
                        
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: viewModel.activeCategory?.gradientColors ?? [.blue, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * CGFloat(viewModel.progress), height: 6)
                            .animation(.easeInOut(duration: 0.25), value: viewModel.progress)
                    }
                }
                .frame(height: 6)
                
                // Content ScrollView
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if let question = viewModel.currentQuestion {
                            // Question Header Pills
                            HStack {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(question.difficulty.color)
                                        .frame(width: 8, height: 8)
                                    Text(question.difficulty.rawValue)
                                        .font(.caption2.weight(.bold))
                                        .foregroundColor(question.difficulty.color)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(question.difficulty.color.opacity(0.12))
                                .clipShape(Capsule())
                                
                                Spacer()
                                
                                if !question.hint.isEmpty {
                                    Button {
                                        viewModel.showingHintAlert = true
                                    } label: {
                                        HStack(spacing: 4) {
                                            Image(systemName: "lightbulb.fill")
                                                .font(.caption)
                                            Text("Hint")
                                                .font(.caption.weight(.semibold))
                                        }
                                        .foregroundColor(.orange)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(Color.orange.opacity(0.12))
                                        .clipShape(Capsule())
                                    }
                                }
                            }
                            
                            // Question Text
                            Text(question.text)
                                .font(.system(.title3, design: .rounded, weight: .bold))
                                .foregroundColor(.primary)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.vertical, 4)
                            
                            // Options List
                            VStack(spacing: 12) {
                                ForEach(0..<question.options.count, id: \.self) { optionIndex in
                                    let isSelected = viewModel.userAnswers[viewModel.currentIndex] == optionIndex
                                    let accentColor = viewModel.activeCategory?.primaryColor ?? .blue
                                    
                                    OptionButton(
                                        index: optionIndex,
                                        text: question.options[optionIndex],
                                        isSelected: isSelected,
                                        accentColor: accentColor
                                    ) {
                                        viewModel.selectOption(optionIndex)
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                }
                
                // Bottom Navigation Dock
                VStack(spacing: 0) {
                    Divider()
                    
                    HStack(spacing: 12) {
                        // Previous button
                        Button {
                            viewModel.previousQuestion()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.headline)
                                .foregroundColor(viewModel.currentIndex > 0 ? .primary : .secondary.opacity(0.4))
                                .frame(width: 48, height: 48)
                                .background(Color(.secondarySystemGroupedBackground))
                                .cornerRadius(14)
                        }
                        .disabled(viewModel.currentIndex == 0)
                        
                        // Question Grid button
                        Button {
                            viewModel.showingOverviewSheet = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "square.grid.2x2")
                                Text("Overview")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(14)
                        }
                        
                        // Next or Submit button
                        let isLast = viewModel.currentIndex == viewModel.questions.count - 1
                        Button {
                            viewModel.nextQuestion()
                        } label: {
                            HStack(spacing: 6) {
                                Text(isLast ? "Submit" : "Next")
                                    .font(.subheadline.weight(.bold))
                                Image(systemName: isLast ? "checkmark.circle.fill" : "chevron.right")
                                    .font(.subheadline.weight(.bold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(
                                isLast
                                ? Color.green
                                : (viewModel.activeCategory?.primaryColor ?? Color.blue)
                            )
                            .cornerRadius(14)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color(.systemGroupedBackground))
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        viewModel.showingExitAlert = true
                    } label: {
                        Image(systemName: "xmark")
                            .font(.body.weight(.bold))
                            .foregroundColor(.secondary)
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 2) {
                        Text(viewModel.activeCategory?.title ?? "Test")
                            .font(.caption.weight(.medium))
                            .foregroundColor(.secondary)
                        
                        Text("Question \(viewModel.currentIndex + 1) of \(viewModel.questions.count)")
                            .font(.subheadline.weight(.bold))
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 12) {
                        if viewModel.isTimed {
                            QuizTimerView(
                                remainingSeconds: viewModel.timeRemaining,
                                totalSeconds: viewModel.totalQuizSeconds
                            )
                        }
                        
                        Button {
                            viewModel.toggleFlag()
                        } label: {
                            Image(systemName: viewModel.isFlagged(index: viewModel.currentIndex) ? "flag.fill" : "flag")
                                .font(.body)
                                .foregroundColor(viewModel.isFlagged(index: viewModel.currentIndex) ? .orange : .secondary)
                        }
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingOverviewSheet) {
                QuestionGridSheet(viewModel: viewModel) {
                    viewModel.submitQuiz()
                }
            }
            .alert("Exit Test?", isPresented: $viewModel.showingExitAlert) {
                Button("Keep Going", role: .cancel) { }
                Button("Exit", role: .destructive) {
                    viewModel.exitQuiz()
                }
            } message: {
                Text("Your progress on this attempt will not be saved.")
            }
            .alert("Submit Test?", isPresented: $viewModel.showingSubmitAlert) {
                Button("Review Questions", role: .cancel) { }
                Button("Submit Now") {
                    viewModel.submitQuiz()
                }
            } message: {
                let unanswered = viewModel.questions.count - viewModel.answeredCount
                if unanswered > 0 {
                    Text("You still have \(unanswered) unanswered question\(unanswered > 1 ? "s" : ""). Are you sure you want to finish?")
                } else {
                    Text("Ready to grade your test?")
                }
            }
            .alert("Helpful Hint", isPresented: $viewModel.showingHintAlert) {
                Button("Got it", role: .cancel) { }
            } message: {
                if let hint = viewModel.currentQuestion?.hint {
                    Text(hint)
                }
            }
        }
    }
}
