import SwiftUI

struct QuizTimerView: View {
    let remainingSeconds: Int
    let totalSeconds: Int
    
    private var isWarning: Bool {
        remainingSeconds <= 30
    }
    
    private var isUrgent: Bool {
        remainingSeconds <= 10
    }
    
    private var formattedTime: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "timer")
                .font(.caption.weight(.bold))
            
            Text(formattedTime)
                .font(.system(.subheadline, design: .monospaced, weight: .bold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            isUrgent
            ? Color.red.opacity(0.18)
            : (isWarning ? Color.orange.opacity(0.18) : Color(.tertiarySystemFill))
        )
        .foregroundColor(
            isUrgent ? .red : (isWarning ? .orange : .primary)
        )
        .clipShape(Capsule())
    }
}
