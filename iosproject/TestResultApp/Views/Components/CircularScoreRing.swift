import SwiftUI

struct CircularScoreRing: View {
    let percentage: Double
    let grade: Grade
    let lineWidth: CGFloat
    let size: CGFloat
    
    @State private var animatedPercentage: Double = 0.0
    
    init(
        percentage: Double,
        grade: Grade,
        lineWidth: CGFloat = 16,
        size: CGFloat = 180
    ) {
        self.percentage = percentage
        self.grade = grade
        self.lineWidth = lineWidth
        self.size = size
    }
    
    var body: some View {
        ZStack {
            // Background track
            Circle()
                .stroke(
                    grade.color.opacity(0.15),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .frame(width: size, height: size)
            
            // Animated fill ring
            Circle()
                .trim(from: 0.0, to: CGFloat(min(animatedPercentage / 100.0, 1.0)))
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            grade.color.opacity(0.7),
                            grade.color
                        ]),
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: size, height: size)
                .animation(.easeOut(duration: 1.2), value: animatedPercentage)
            
            // Center content
            VStack(spacing: 4) {
                Text("\(Int(animatedPercentage.rounded()))%")
                    .font(.system(size: size * 0.22, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                Text(grade.rawValue)
                    .font(.system(size: size * 0.12, weight: .heavy, design: .rounded))
                    .foregroundColor(grade.color)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 2)
                    .background(grade.color.opacity(0.15))
                    .clipShape(Capsule())
            }
        }
        .onAppear {
            withAnimation {
                animatedPercentage = percentage
            }
        }
    }
}
