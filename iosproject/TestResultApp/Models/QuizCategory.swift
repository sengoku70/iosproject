import UIKit

enum QuizCategorySection: Int, CaseIterable {
    case coreTracks = 0
    case practiceModes = 1

    var headerTitle: String {
        switch self {
        case .coreTracks: return "Core Technical Tracks"
        case .practiceModes: return "Special Practice & Blitz"
        }
    }

    var footerTitle: String {
        switch self {
        case .coreTracks: return "Select any track to review study notes, media briefings, and quizzes."
        case .practiceModes: return "Mixed challenges combine questions across all domains for bonus XP."
        }
    }
}

enum QuizCategory: String, CaseIterable, Identifiable, Codable {
    case iosSwift = "ios_swift"
    case dataStructures = "data_structures"
    case generalTech = "general_tech"
    case webArchitecture = "web_architecture"
    case techCommunication = "tech_communication"
    case quickQuiz = "quick_quiz"

    var id: String { rawValue }

    var section: QuizCategorySection {
        switch self {
        case .quickQuiz: return .practiceModes
        default: return .coreTracks
        }
    }

    static func categories(in section: QuizCategorySection) -> [QuizCategory] {
        allCases.filter { $0.section == section }
    }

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
        case .iosSwift: return "UIKit, MVVM, Swift Concurrency, ARC & Type Safety"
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

    var primaryColor: UIColor {
        switch self {
        case .iosSwift: return .systemOrange
        case .dataStructures: return .systemBlue
        case .generalTech: return .systemPurple
        case .webArchitecture: return .systemTeal
        case .techCommunication: return UIColor(red: 0.9, green: 0.25, blue: 0.55, alpha: 1.0)
        case .quickQuiz: return .systemYellow
        }
    }

    var docsURLString: String {
        switch self {
        case .iosSwift: return "https://docs.swift.org/swift-book/documentation/the-swift-programming-language/"
        case .dataStructures: return "https://en.wikipedia.org/wiki/Data_structure"
        case .generalTech: return "https://en.wikipedia.org/wiki/Computer_science"
        case .webArchitecture: return "https://developer.mozilla.org/en-US/docs/Web/HTTP"
        case .techCommunication: return "https://en.wikipedia.org/wiki/Request_for_Comments"
        case .quickQuiz: return "https://developer.apple.com/documentation/uikit"
        }
    }

    var lessonSummary: String {
        switch self {
        case .iosSwift:
            return """
            Key Concepts — iOS & Swift:
            • Value types (struct, enum) vs Reference types (class) and ARC memory safety.
            • Early exit validation with `guard` and safe optional unwrapping (`if let`).
            • MVVM separates ViewControllers from business logic in ViewModels.
            • UIKit essentials: UITableView dataSource/delegate, Navigation Controllers, and Auto Layout.
            """
        case .dataStructures:
            return """
            Key Concepts — Data Structures & Algorithms:
            • Big-O measures worst-case time & space growth as input size scales.
            • Hash Tables offer O(1) average lookup; Binary Search Trees offer O(log n) balanced search.
            • Heaps power priority queues and Dijkstra's shortest-path algorithm.
            • Dynamic Programming caches overlapping subproblems to avoid exponential work.
            """
        case .generalTech:
            return """
            Key Concepts — Core Computer Science:
            • Processes have isolated memory; threads share process memory for faster switching.
            • TCP uses a 3-way handshake (SYN, SYN-ACK, ACK) for reliable ordered delivery.
            • HTTP status codes: 2xx Success, 4xx Client Error, 5xx Server Error.
            • ACID properties guarantee reliable database transactions.
            """
        case .webArchitecture:
            return """
            Key Concepts — Cloud & Web Systems:
            • REST uses stateless HTTP methods (GET, POST, PUT, DELETE) on resource URLs.
            • CAP Theorem: during network partitions, distributed systems trade off Consistency vs Availability.
            • CDNs cache static assets near users to lower latency.
            • Circuit Breakers prevent cascading failures when downstream services stall.
            """
        case .techCommunication:
            return """
            Key Concepts — Technical Communication:
            • BLUF (Bottom Line Up Front) puts the core recommendation at the start.
            • ADRs/RFCs capture context, trade-offs, and alternatives considered.
            • Blameless post-mortems focus on systemic safeguards rather than individual blame.
            • Constructive code reviews critique code with rationale and open questions.
            """
        case .quickQuiz:
            return """
            Mixed Quick Challenge Rules:
            • Pulls randomized questions across all 5 technical domains.
            • Consecutive correct answers build a Combo Multiplier (x1.5 at 3+, x2.0 at 5+).
            • Great for short 2-minute practice sessions between classes!
            """
        }
    }

    /// Public Creative Commons / Apple sample video stream for AVPlayer demonstration (Unit V).
    var sampleVideoURLString: String {
        "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4"
    }
}
