import SwiftUI

struct ResultRowCard: View {
    let result: TestResult
    
    var body: some View {
        HStack(spacing: 14) {
            // Category Icon
            Image(systemName: result.category.iconName)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 44, height: 44)
                .background(
                    LinearGradient(
                        colors: result.category.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            
            // Details
            VStack(alignment: .leading, spacing: 4) {
                Text(result.categoryTitle)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    Text(result.formattedDate)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    Text("•")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    Text(result.formattedDuration)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Score & Grade
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(Int(result.scorePercentage.rounded()))%")
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundColor(result.grade.color)
                
                Text(result.grade.rawValue)
                    .font(.caption2.weight(.heavy))
                    .foregroundColor(result.grade.color)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(result.grade.color.opacity(0.12))
                    .clipShape(Capsule())
            }
            
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundColor(.secondary.opacity(0.4))
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.02), radius: 4, x: 0, y: 2)
    }
}
