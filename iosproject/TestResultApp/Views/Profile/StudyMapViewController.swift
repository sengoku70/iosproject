import UIKit
import MapKit

private final class StudySpotAnnotation: NSObject, MKAnnotation {
    let spot: StudySpot
    var coordinate: CLLocationCoordinate2D { spot.coordinate }
    var title: String? { spot.name }
    var subtitle: String? { spot.subtitle }

    init(spot: StudySpot) {
        self.spot = spot
    }
}

final class StudyMapViewController: UIViewController, MKMapViewDelegate {
    private let mapView = MKMapView()
    private let infoLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.subviews.forEach { $0.removeFromSuperview() }
        title = "Campus Study Spots"
        setupUI()
        loadAnnotations()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        infoLabel.text = "Tap any pin and select 'Check In' to earn bonus XP and unlock the Study Spotter badge!"
        infoLabel.font = .preferredFont(forTextStyle: .footnote)
        infoLabel.textColor = .secondaryLabel
        infoLabel.textAlignment = .center
        infoLabel.numberOfLines = 0
        infoLabel.translatesAutoresizingMaskIntoConstraints = false

        mapView.translatesAutoresizingMaskIntoConstraints = false
        mapView.delegate = self

        view.addSubview(infoLabel)
        view.addSubview(mapView)

        NSLayoutConstraint.activate([
            infoLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            infoLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            infoLabel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),

            mapView.topAnchor.constraint(equalTo: infoLabel.bottomAnchor, constant: 8),
            mapView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mapView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mapView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    private func loadAnnotations() {
        let spots = StudySpot.sampleSpots
        let annotations = spots.map { StudySpotAnnotation(spot: $0) }
        mapView.addAnnotations(annotations)

        if let first = spots.first {
            let region = MKCoordinateRegion(
                center: first.coordinate,
                latitudinalMeters: 900,
                longitudinalMeters: 900
            )
            mapView.setRegion(region, animated: false)
        }
    }

    // MARK: - MKMapViewDelegate
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        guard annotation is StudySpotAnnotation else { return nil }
        let identifier = "StudySpotPin"
        let view = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKMarkerAnnotationView
            ?? MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)

        view.annotation = annotation
        view.canShowCallout = true
        view.markerTintColor = .systemIndigo
        view.glyphImage = UIImage(systemName: "book.fill")

        let checkInButton = UIButton(type: .detailDisclosure)
        checkInButton.setImage(UIImage(systemName: "checkmark.seal.fill"), for: .normal)
        view.rightCalloutAccessoryView = checkInButton
        return view
    }

    func mapView(
        _ mapView: MKMapView,
        annotationView view: MKAnnotationView,
        calloutAccessoryControlTapped control: UIControl
    ) {
        guard let spotAnnotation = view.annotation as? StudySpotAnnotation else { return }
        let spot = spotAnnotation.spot
        let result = GamificationService.shared.checkInStudySpot(spot)
        NotificationCenter.default.post(name: .userProfileDidChange, object: nil)

        let title: String
        let message: String
        if result.xpAwarded > 0 {
            SoundFeedbackService.shared.playCorrect()
            title = "Checked In at \(spot.name)!"
            if let badge = result.unlockedBadge {
                message = "Earned +\(result.xpAwarded) XP and unlocked '\(badge.title)' (+\(badge.bonusXP) XP)!"
            } else {
                message = "Earned +\(result.xpAwarded) XP for studying here!"
            }
        } else {
            title = "Already Checked In"
            message = "You have already collected the study check-in XP for \(spot.name)."
        }

        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Great!", style: .default))
        present(alert, animated: true)
    }
}

