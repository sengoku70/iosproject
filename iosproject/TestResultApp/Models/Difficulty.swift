import UIKit

enum Difficulty: String, CaseIterable, Codable, Identifiable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"

    var id: String { rawValue }

    var color: UIColor {
        switch self {
        case .easy: return .systemGreen
        case .medium: return .systemOrange
        case .hard: return .systemRed
        }
    }
}
