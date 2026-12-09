import SwiftUI

struct HistoryView: View {
    @ObservedObject var historyStore = HistoryStorage.shared
    
    @State private var selectedCategory: QuizCategory? = nil
    @State private var selectedResult: TestResult? = nil
    @State private var showingClearConfirmation: Bool = false
    
    private var filteredResults: [TestResult] {
        if let cat = selectedCategory {
            return historyStore.results.filter { $0.category == cat }
        }
        return historyStore.results
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Category Filter Pills
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterPill(
                            title: "All (\(historyStore.results.count))",
                            isSelected: selectedCategory == nil
                        ) {
                            selectedCategory = nil
                        }
                        
                        ForEach(QuizCategory.allCases) { cat in
                            let count = historyStore.results.filter { $0.category == cat }.count
                            FilterPill(
                                title: "\(cat.title) (\(count))",
                                isSelected: selectedCategory == cat
                            ) {
                                selectedCategory = cat
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }
                .background(Color(.systemGroupedBackground))
                
                // History List / Empty State
                if filteredResults.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 56))
                            .foregroundColor(.secondary.opacity(0.4))
                        
                        Text("No Test Results Yet")
                            .font(.title3.bold())
                        
                        Text("Complete an assessment test to see your performance history, score breakdown, and answer reviews here.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(filteredResults) { result in
                            ResultRowCard(result: result)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    selectedResult = result
                                }
                        }
                        .onDelete { indexSet in
                            historyStore.delete(at: indexSet)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Test History")
            .toolbar {
                if !historyStore.results.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(role: .destructive) {
                            showingClearConfirmation = true
                        } label: {
                            Image(systemName: "trash")
                                .foregroundColor(.red)
                        }
                    }
                }
            }
            .sheet(item: $selectedResult) { item in
                ResultView(result: item)
            }
            .confirmationDialog(
                "Clear History?",
                isPresented: $showingClearConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete All History", role: .destructive) {
                    historyStore.clearAll()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Are you sure you want to permanently delete all recorded test results?")
            }
        }
    }
}

private struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(isSelected ? .bold : .medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    isSelected ? Color.blue : Color(.secondarySystemGroupedBackground)
                )
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(Capsule())
                .shadow(
                    color: isSelected ? Color.blue.opacity(0.2) : Color.black.opacity(0.02),
                    radius: 3,
                    x: 0,
                    y: 1
                )
        }
    }
}
