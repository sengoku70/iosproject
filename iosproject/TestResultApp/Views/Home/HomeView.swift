import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: QuizViewModel
    @ObservedObject var historyStore = HistoryStorage.shared
    
    @State private var configuringCategory: QuizCategory? = nil
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good Morning" }
        if hour < 17 { return "Good Afternoon" }
        return "Good Evening"
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header Greeting
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(greeting)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text("Ready to test your skills?")
                                    .font(.title2.bold())
                            }
                            Spacer()
                            
                            // App Badge
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 4)
                    
                    // Quick Stats Bar
                    HStack(spacing: 12) {
                        StatCard(
                            title: "Tests Taken",
                            value: "\(historyStore.totalTestsTaken)",
                            icon: "list.clipboard.fill",
                            color: .blue
                        )
                        
                        StatCard(
                            title: "Average Score",
                            value: historyStore.results.isEmpty ? "—" : "\(Int(historyStore.averageScore.rounded()))%",
                            icon: "percent",
                            color: .purple
                        )
                        
                        StatCard(
                            title: "Best Score",
                            value: historyStore.results.isEmpty ? "—" : "\(Int(historyStore.bestScore.rounded()))%",
                            icon: "trophy.fill",
                            color: .yellow
                        )
                    }
                    .padding(.horizontal)
                    
                    // Hero Card: Quick Blitz or 30-Question Comprehensive Test
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    Image(systemName: "bolt.fill")
                                        .foregroundColor(.yellow)
                                    Text("MIXED CHALLENGE")
                                        .font(.caption.weight(.heavy))
                                        .foregroundColor(.white.opacity(0.9))
                                }
                                
                                Text("Comprehensive Tech Assessment")
                                    .font(.title3.bold())
                                    .foregroundColor(.white)
                                
                                Text("Randomized questions drawn across all technical subjects including Tech Communication, iOS, CS, and Cloud.")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.85))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            
                            Spacer()
                        }
                        
                        HStack(spacing: 10) {
                            Button {
                                viewModel.startQuiz(
                                    category: .quickQuiz,
                                    questionCount: 5,
                                    timeLimitMinutes: 2
                                )
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "bolt.fill")
                                    Text("5-Q Blitz")
                                        .font(.subheadline.weight(.bold))
                                }
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.white)
                                .cornerRadius(12)
                            }
                            
                            Button {
                                viewModel.startQuiz(
                                    category: .quickQuiz,
                                    questionCount: 30,
                                    timeLimitMinutes: 15
                                )
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "list.clipboard.fill")
                                    Text("30-Q Full Test")
                                        .font(.subheadline.weight(.bold))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.white.opacity(0.25))
                                .cornerRadius(12)
                            }
                            
                            Button {
                                configuringCategory = .quickQuiz
                            } label: {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Color.white.opacity(0.25))
                                    .cornerRadius(12)
                            }
                        }
                    }
                    .padding(20)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 0.15, green: 0.18, blue: 0.35),
                                Color(red: 0.25, green: 0.3, blue: 0.6)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(20)
                    .shadow(color: Color.blue.opacity(0.2), radius: 10, x: 0, y: 5)
                    .padding(.horizontal)
                    
                    // Categories Section
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Assessment Categories")
                            .font(.title3.bold())
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ForEach(QuizCategory.allCases.filter { $0 != .quickQuiz }) { category in
                                let count = QuestionBank.shared.count(for: category)
                                CategoryCard(
                                    category: category,
                                    questionCount: count
                                ) {
                                    configuringCategory = category
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Recent Results Section (if available)
                    if !historyStore.results.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Recent Results")
                                    .font(.title3.bold())
                                Spacer()
                            }
                            .padding(.horizontal)
                            
                            VStack(spacing: 8) {
                                ForEach(Array(historyStore.results.prefix(3))) { res in
                                    ResultRowCard(result: res)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Test & Result")
            .sheet(item: $configuringCategory) { cat in
                TestConfigSheet(category: cat) { count, timerMinutes in
                    viewModel.startQuiz(
                        category: cat,
                        questionCount: count,
                        timeLimitMinutes: timerMinutes
                    )
                }
            }
            .fullScreenCover(isPresented: $viewModel.isQuizActive) {
                if viewModel.showingResults, let result = viewModel.activeResult {
                    ResultView(
                        result: result,
                        onRetake: {
                            viewModel.retakeCurrentTest()
                        },
                        onDone: {
                            viewModel.exitQuiz()
                        }
                    )
                } else {
                    ActiveQuizView(viewModel: viewModel)
                }
            }
        }
    }
}
