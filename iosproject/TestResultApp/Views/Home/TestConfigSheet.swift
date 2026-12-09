import SwiftUI

struct TestConfigSheet: View {
    let category: QuizCategory
    let onStart: (Int, Int?) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedCount: Int = 5
    @State private var selectedTimerMinutes: Int = 5
    @State private var isTimerEnabled: Bool = true
    
    private var totalAvailable: Int {
        QuestionBank.shared.count(for: category)
    }
    
    private var availableCounts: [Int] {
        let presets = [5, 10, 15, 20, 30]
        let filtered = presets.filter { $0 <= totalAvailable }
        if filtered.isEmpty {
            return [totalAvailable]
        }
        if !filtered.contains(totalAvailable) && totalAvailable > 5 {
            var combined = filtered
            combined.append(totalAvailable)
            return combined.sorted()
        }
        return filtered
    }
    
    private var timerOptions: [Int] {
        if selectedCount >= 20 {
            return [5, 10, 15, 20]
        } else if selectedCount >= 10 {
            return [3, 5, 8, 10]
        } else {
            return [1, 2, 3, 5]
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Category Banner
                    HStack(spacing: 16) {
                        Image(systemName: category.iconName)
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 58, height: 58)
                            .background(
                                LinearGradient(
                                    colors: category.gradientColors,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(category.title)
                                    .font(.title3.bold())
                                Spacer()
                                Text("\(totalAvailable) Qs Available")
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(category.primaryColor)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(category.primaryColor.opacity(0.12))
                                    .clipShape(Capsule())
                            }
                            
                            Text(category.subtitle)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(16)
                    
                    // Question Count Selector
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Select Number of Questions")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("\(selectedCount) questions")
                                .font(.caption.weight(.bold))
                                .foregroundColor(category.primaryColor)
                        }
                        
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 85), spacing: 10)], spacing: 10) {
                            ForEach(availableCounts, id: \.self) { count in
                                Button {
                                    selectedCount = count
                                    // Adjust default timer if needed
                                    if count >= 20 && selectedTimerMinutes < 10 {
                                        selectedTimerMinutes = 15
                                    } else if count >= 10 && selectedTimerMinutes < 5 {
                                        selectedTimerMinutes = 5
                                    }
                                } label: {
                                    VStack(spacing: 2) {
                                        Text("\(count)")
                                            .font(.title3.weight(.bold))
                                        Text("Questions")
                                            .font(.caption2)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(
                                        selectedCount == count
                                        ? category.primaryColor.opacity(0.15)
                                        : Color(.secondarySystemGroupedBackground)
                                    )
                                    .foregroundColor(
                                        selectedCount == count ? category.primaryColor : .primary
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(
                                                selectedCount == count ? category.primaryColor : Color.clear,
                                                lineWidth: 2
                                            )
                                    )
                                    .cornerRadius(12)
                                }
                            }
                        }
                    }
                    
                    // Timer Toggle and Selector
                    VStack(alignment: .leading, spacing: 12) {
                        Toggle(isOn: $isTimerEnabled) {
                            HStack {
                                Image(systemName: "timer")
                                    .foregroundColor(category.primaryColor)
                                Text("Timed Assessment")
                                    .font(.subheadline.weight(.semibold))
                            }
                        }
                        .tint(category.primaryColor)
                        
                        if isTimerEnabled {
                            HStack(spacing: 10) {
                                ForEach(timerOptions, id: \.self) { minutes in
                                    Button {
                                        selectedTimerMinutes = minutes
                                    } label: {
                                        Text("\(minutes) min")
                                            .font(.subheadline.weight(selectedTimerMinutes == minutes ? .bold : .medium))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(
                                                selectedTimerMinutes == minutes
                                                ? category.primaryColor.opacity(0.15)
                                                : Color(.secondarySystemGroupedBackground)
                                            )
                                            .foregroundColor(
                                                selectedTimerMinutes == minutes ? category.primaryColor : .primary
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(
                                                        selectedTimerMinutes == minutes ? category.primaryColor : Color.clear,
                                                        lineWidth: 2
                                                    )
                                            )
                                            .cornerRadius(10)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(16)
                    
                    // Start Button
                    Button {
                        dismiss()
                        onStart(selectedCount, isTimerEnabled ? selectedTimerMinutes : nil)
                    } label: {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("Start \(selectedCount)-Question Test")
                                .font(.headline)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: category.gradientColors,
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: category.primaryColor.opacity(0.35), radius: 8, x: 0, y: 4)
                    }
                    .padding(.top, 8)
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Configure Test")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .onAppear {
            if let first = availableCounts.first {
                if !availableCounts.contains(selectedCount) {
                    selectedCount = first
                }
            }
        }
    }
}
