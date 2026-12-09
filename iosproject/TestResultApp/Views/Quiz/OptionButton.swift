import SwiftUI

struct OptionButton: View {
    let index: Int
    let text: String
    let isSelected: Bool
    let accentColor: Color
    let action: () -> Void
    
    private var optionLetter: String {
        let letters = ["A", "B", "C", "D", "E"]
        return index < letters.count ? letters[index] : "\(index + 1)"
    }
    
    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 14) {
                // Option letter badge
                Text(optionLetter)
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundColor(isSelected ? .white : .primary)
                    .frame(width: 32, height: 32)
                    .background(
                        isSelected ? accentColor : Color(.systemFill)
                    )
                    .clipShape(Circle())
                
                // Option text
                Text(text)
                    .font(.system(.body, design: .default))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(accentColor)
                        .font(.title3)
                }
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                isSelected ? accentColor.opacity(0.12) : Color(.secondarySystemGroupedBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isSelected ? accentColor : Color(.separator).opacity(0.3),
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .cornerRadius(16)
            .shadow(
                color: isSelected ? accentColor.opacity(0.15) : Color.black.opacity(0.02),
                radius: 4,
                x: 0,
                y: 2
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}
