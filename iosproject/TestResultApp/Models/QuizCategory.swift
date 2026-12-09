import SwiftUI

enum QuizCategory: String, CaseIterable, Identifiable, Codable {
    case iosSwift = "ios_swift"
    case dataStructures = "data_structures"
    case generalTech = "general_tech"
    case webArchitecture = "web_architecture"
    case techCommunication = "tech_communication"
    case quickQuiz = "quick_quiz"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .iosSwift: return "iOS & Swift"
        case .dataStructures: return "Data Structures & Algos"
        case .generalTech: return "Tech & Computer Science"
        case .webArchitecture: return "Cloud & Web Systems"
        case .techCommunication: return "Tech Communication"
        case .quickQuiz: return "Mixed Quick Challenge"
        }
    }
    
    var subtitle: String {
        switch self {
        case .iosSwift: return "SwiftUI, Swift Concurrency, ARC & Type Safety"
        case .dataStructures: return "Big-O, Trees, Graphs, Sorting & Complexity"
        case .generalTech: return "Operating Systems, Networking & Protocol Basics"
        case .webArchitecture: return "APIs, Microservices, Databases & Caching"
        case .techCommunication: return "RFCs, Code Reviews, Incident Post-mortems & Alignment"
        case .quickQuiz: return "Rapid-fire blitz testing across all technical domains"
        }
    }
    
    var iconName: String {
        switch self {
        case .iosSwift: return "swift"
        case .dataStructures: return "point.3.connected.trianglepath.dotted"
        case .generalTech: return "cpu"
        case .webArchitecture: return "network"
        case .techCommunication: return "bubble.left.and.bubble.right.fill"
        case .quickQuiz: return "bolt.fill"
        }
    }
    
    var primaryColor: Color {
        switch self {
        case .iosSwift: return .orange
        case .dataStructures: return .blue
        case .generalTech: return .purple
        case .webArchitecture: return .teal
        case .techCommunication: return Color(red: 0.9, green: 0.25, blue: 0.55)
        case .quickQuiz: return .yellow
        }
    }
    
    var gradientColors: [Color] {
        switch self {
        case .iosSwift:
            return [Color(red: 1.0, green: 0.45, blue: 0.2), Color(red: 0.9, green: 0.2, blue: 0.3)]
        case .dataStructures:
            return [Color(red: 0.2, green: 0.5, blue: 1.0), Color(red: 0.1, green: 0.3, blue: 0.8)]
        case .generalTech:
            return [Color(red: 0.65, green: 0.3, blue: 0.95), Color(red: 0.45, green: 0.15, blue: 0.8)]
        case .webArchitecture:
            return [Color(red: 0.1, green: 0.7, blue: 0.75), Color(red: 0.1, green: 0.5, blue: 0.7)]
        case .techCommunication:
            return [Color(red: 0.95, green: 0.3, blue: 0.55), Color(red: 0.75, green: 0.15, blue: 0.65)]
        case .quickQuiz:
            return [Color(red: 0.95, green: 0.7, blue: 0.1), Color(red: 0.95, green: 0.45, blue: 0.1)]
        }
    }
}
