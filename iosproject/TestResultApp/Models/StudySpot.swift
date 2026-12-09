import Foundation
import CoreLocation

struct StudySpot: Identifiable {
    let id: String
    let name: String
    let subtitle: String
    let coordinate: CLLocationCoordinate2D
    let bonusXP: Int

    static let sampleSpots: [StudySpot] = [
        StudySpot(
            id: "central_library",
            name: "Central Engineering Library",
            subtitle: "Quiet Zone • +30 XP Check-In",
            coordinate: CLLocationCoordinate2D(latitude: 31.2554, longitude: 75.7049),
            bonusXP: 30
        ),
        StudySpot(
            id: "ios_dev_lab",
            name: "iOS & Mobile Innovation Lab",
            subtitle: "Swift & Xcode Practice Hub • +30 XP",
            coordinate: CLLocationCoordinate2D(latitude: 31.2536, longitude: 75.7031),
            bonusXP: 30
        ),
        StudySpot(
            id: "student_cafe",
            name: "Campus Brew & Study Lounge",
            subtitle: "Peer Quiz Sessions • +20 XP",
            coordinate: CLLocationCoordinate2D(latitude: 31.2562, longitude: 75.7068),
            bonusXP: 20
        ),
        StudySpot(
            id: "cs_auditorium",
            name: "CS Commons & Collaboration Hall",
            subtitle: "Group Review Zone • +25 XP",
            coordinate: CLLocationCoordinate2D(latitude: 31.2521, longitude: 75.7056),
            bonusXP: 25
        )
    ]
}

