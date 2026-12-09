import SwiftUI

struct AnalyticsView: View {
    @ObservedObject var historyStore = HistoryStorage.shared
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if historyStore.results.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "chart.bar.xaxis")
                                .font(.system(size: 56))
                                .foregroundColor(.secondary.opacity(0.4))
                            
                            Text("No Analytics Data")
                                .font(.title3.bold())
                            
                            Text("Take tests to unlock deep performance metrics, accuracy rates, and category mastery.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }
                        .padding(.top, 80)
                    } else {
                        // High-Level Summary Grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            StatCard(
                                title: "Tests Taken",
                                value: "\(historyStore.totalTestsTaken)",
                                subtitle: "\(historyStore.totalQuestionsAnswered) questions",
                                icon: "list.clipboard.fill",
                                color: .blue
                            )
                            
                            StatCard(
                                title: "Average Score",
                                value: "\(Int(historyStore.averageScore.rounded()))%",
                                subtitle: "All categories",
                                icon: "percent",
                                color: .purple
                            )
                            
                            StatCard(
                                title: "Best Score",
                                value: "\(Int(historyStore.bestScore.rounded()))%",
                                subtitle: "Personal best",
                                icon: "trophy.fill",
                                color: .yellow
                            )
                            
                            StatCard(
                                title: "Pass Rate",
                                value: "\(Int(historyStore.passRatePercentage.rounded()))%",
                                subtitle: "\(historyStore.passCount) passed",
                                icon: "checkmark.seal.fill",
                                color: .green
                            )
                        }
                        
                        // Category Mastery Card
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Category Mastery")
                                .font(.headline)
                            
                            ForEach(QuizCategory.allCases) { category in
                                let avg = historyStore.averageScore(for: category)
                                let tests = historyStore.results.filter { $0.category == category }.count
                                
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Image(systemName: category.iconName)
                                            .foregroundColor(category.primaryColor)
                                            .frame(width: 20)
                                        
                                        Text(category.title)
                                            .font(.subheadline.weight(.semibold))
                                        
                                        Spacer()
                                        
                                        if tests > 0 {
                                            Text("\(Int(avg.rounded()))% avg (\(tests) test\(tests > 1 ? "s" : ""))")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        } else {
                                            Text("Not attempted")
                                                .font(.caption)
                                                .foregroundColor(.secondary.opacity(0.6))
                                        }
                                    }
                                    
                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            Capsule()
                                                .fill(Color(.tertiarySystemFill))
                                                .frame(height: 8)
                                            
                                            Capsule()
                                                .fill(
                                                    LinearGradient(
                                                        colors: category.gradientColors,
                                                        startPoint: .leading,
                                                        endPoint: .trailing
                                                    )
                                                )
                                                .frame(width: geo.size.width * CGFloat(avg / 100.0), height: 8)
                                        }
                                    }
                                    .frame(height: 8)
                                }
                            }
                        }
                        .padding(16)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(16)
                        
                        // Grade Distribution Card
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Grade Breakdown")
                                .font(.headline)
                            
                            HStack(spacing: 10) {
                                ForEach([Grade.aPlus, Grade.a, Grade.b, Grade.c, Grade.f], id: \.rawValue) { grade in
                                    let count = historyStore.results.filter { $0.grade == grade }.count
                                    VStack(spacing: 4) {
                                        Text(grade.rawValue)
                                            .font(.subheadline.weight(.bold))
                                            .foregroundColor(grade.color)
                                        
                                        Text("\(count)")
                                            .font(.title3.weight(.heavy))
                                            .foregroundColor(.primary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(grade.color.opacity(0.1))
                                    .cornerRadius(12)
                                }
                            }
                        }
                        .padding(16)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(16)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Analytics & Stats")
        }
    }
}
