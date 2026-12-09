import SwiftUI

struct ScoreBreakdownBar: View {
    let correct: Int
    let incorrect: Int
    let unanswered: Int
    let total: Int
    
    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in
                HStack(spacing: 2) {
                    if correct > 0 {
                        Rectangle()
                            .fill(Color.green)
                            .frame(width: geo.size.width * CGFloat(Double(correct) / Double(total)))
                    }
                    if incorrect > 0 {
                        Rectangle()
                            .fill(Color.red)
                            .frame(width: geo.size.width * CGFloat(Double(incorrect) / Double(total)))
                    }
                    if unanswered > 0 {
                        Rectangle()
                            .fill(Color.secondary.opacity(0.3))
                            .frame(width: geo.size.width * CGFloat(Double(unanswered) / Double(total)))
                    }
                }
                .clipShape(Capsule())
            }
            .frame(height: 10)
            
            HStack {
                HStack(spacing: 4) {
                    Circle().fill(Color.green).frame(width: 8, height: 8)
                    Text("\(correct) Correct")
                        .font(.caption2.weight(.medium))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                HStack(spacing: 4) {
                    Circle().fill(Color.red).frame(width: 8, height: 8)
                    Text("\(incorrect) Incorrect")
                        .font(.caption2.weight(.medium))
                        .foregroundColor(.secondary)
                }
                
                if unanswered > 0 {
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Circle().fill(Color.secondary.opacity(0.5)).frame(width: 8, height: 8)
                        Text("\(unanswered) Skipped")
                            .font(.caption2.weight(.medium))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
}
