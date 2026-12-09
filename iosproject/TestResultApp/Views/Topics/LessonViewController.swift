import UIKit
import AVKit
import AVFoundation

final class LessonViewController: UIViewController {
    var category: QuizCategory = .iosSwift

    private let scrollView = UIScrollView()
    private let notesTextView = UITextView()
    private let audioBriefingButton = UIButton(type: .system)
    private let videoLessonButton = UIButton(type: .system)
    private let webDocsButton = UIButton(type: .system)
    private let startQuizButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.subviews.forEach { $0.removeFromSuperview() }
        title = category.title
        setupUI()

        SoundFeedbackService.shared.onSpeechStateChanged = { [weak self] isSpeaking in
            DispatchQueue.main.async {
                let title = isSpeaking ? "Stop Audio Briefing" : "Listen to Audio Briefing (+15 XP)"
                self?.audioBriefingButton.setTitle(title, for: .normal)
            }
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        SoundFeedbackService.shared.stopAudioBriefing()
    }

    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24)
        ])

        // Header Card
        let headerCard = UIView()
        headerCard.backgroundColor = category.primaryColor
        headerCard.layer.cornerRadius = 16

        let iconView = UIImageView(image: UIImage(systemName: category.iconName))
        iconView.tintColor = .white
        iconView.contentMode = .scaleAspectFit
        iconView.widthAnchor.constraint(equalToConstant: 36).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 36).isActive = true

        let headerTitle = UILabel()
        headerTitle.text = category.title
        headerTitle.font = .systemFont(ofSize: 22, weight: .bold)
        headerTitle.textColor = .white

        let headerSub = UILabel()
        headerSub.text = category.subtitle
        headerSub.font = .preferredFont(forTextStyle: .subheadline)
        headerSub.textColor = .white.withAlphaComponent(0.9)
        headerSub.numberOfLines = 0

        let headerTextStack = UIStackView(arrangedSubviews: [headerTitle, headerSub])
        headerTextStack.axis = .vertical
        headerTextStack.spacing = 4

        let headerRow = UIStackView(arrangedSubviews: [iconView, headerTextStack])
        headerRow.axis = .horizontal
        headerRow.alignment = .center
        headerRow.spacing = 12
        headerRow.translatesAutoresizingMaskIntoConstraints = false
        headerCard.addSubview(headerRow)

        NSLayoutConstraint.activate([
            headerRow.topAnchor.constraint(equalTo: headerCard.topAnchor, constant: 16),
            headerRow.leadingAnchor.constraint(equalTo: headerCard.leadingAnchor, constant: 16),
            headerRow.trailingAnchor.constraint(equalTo: headerCard.trailingAnchor, constant: -16),
            headerRow.bottomAnchor.constraint(equalTo: headerCard.bottomAnchor, constant: -16)
        ])

        // Study Notes (UITextView)
        notesTextView.text = category.lessonSummary
        notesTextView.font = .preferredFont(forTextStyle: .body)
        notesTextView.isEditable = false
        notesTextView.isScrollEnabled = false
        notesTextView.backgroundColor = .secondarySystemGroupedBackground
        notesTextView.layer.cornerRadius = 14
        notesTextView.textContainerInset = UIEdgeInsets(top: 14, left: 12, bottom: 14, right: 12)
        notesTextView.adjustsFontForContentSizeCategory = true

        // Media & Web Buttons
        configureActionButton(
            audioBriefingButton,
            title: "Listen to Audio Briefing (+15 XP)",
            icon: "speaker.wave.2.fill",
            background: .systemTeal,
            action: #selector(playAudioBriefingTapped)
        )

        configureActionButton(
            videoLessonButton,
            title: "Watch Video Explainer (AVPlayer)",
            icon: "play.rectangle.fill",
            background: .systemPurple,
            action: #selector(playVideoTapped)
        )

        configureActionButton(
            webDocsButton,
            title: "Read Official Reference (WKWebView)",
            icon: "safari.fill",
            background: .systemBlue,
            action: #selector(openWebDocsTapped)
        )

        configureActionButton(
            startQuizButton,
            title: "Start 5-Question Topic Quiz",
            icon: "checkmark.circle.fill",
            background: .systemIndigo,
            action: #selector(startQuizTapped)
        )

        stack.addArrangedSubview(headerCard)
        stack.addArrangedSubview(notesTextView)
        stack.addArrangedSubview(audioBriefingButton)
        stack.addArrangedSubview(videoLessonButton)
        stack.addArrangedSubview(webDocsButton)
        stack.setCustomSpacing(18, after: webDocsButton)
        stack.addArrangedSubview(startQuizButton)
    }

    private func configureActionButton(
        _ button: UIButton,
        title: String,
        icon: String,
        background: UIColor,
        action: Selector
    ) {
        var config = UIButton.Configuration.filled()
        config.title = title
        config.image = UIImage(systemName: icon)
        config.imagePadding = 8
        config.baseBackgroundColor = background
        config.baseForegroundColor = .white
        config.cornerStyle = .medium
        button.configuration = config
        button.heightAnchor.constraint(equalToConstant: 48).isActive = true
        button.addTarget(self, action: action, for: .touchUpInside)
    }

    @objc private func playAudioBriefingTapped() {
        SoundFeedbackService.shared.toggleAudioBriefing(text: category.lessonSummary)
        rewardLessonStudy()
    }

    @objc private func playVideoTapped() {
        guard let url = URL(string: category.sampleVideoURLString) else { return }
        let player = AVPlayer(url: url)
        let playerVC = AVPlayerViewController()
        playerVC.player = player
        rewardLessonStudy()
        present(playerVC, animated: true) {
            player.play()
        }
    }

    @objc private func openWebDocsTapped() {
        rewardLessonStudy()
        performSegue(withIdentifier: "showWebDocsSegue", sender: category)
    }

    @objc private func startQuizTapped() {
        SoundFeedbackService.shared.playSelectionTap()
        performSegue(withIdentifier: "showQuizFromLessonSegue", sender: category)
    }

    private func rewardLessonStudy() {
        if let badge = GamificationService.shared.markLessonCompleted(for: category) {
            NotificationCenter.default.post(name: .userProfileDidChange, object: nil)
            let alert = UIAlertController(
                title: "Badge Unlocked: \(badge.title)!",
                message: "You earned +\(badge.bonusXP) Bonus XP for studying a micro-lesson.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "Awesome!", style: .default))
            present(alert, animated: true)
        } else {
            NotificationCenter.default.post(name: .userProfileDidChange, object: nil)
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showWebDocsSegue",
           let dest = segue.destination as? WebDocsViewController {
            dest.urlString = category.docsURLString
            dest.pageTitle = "\(category.title) Docs"
        } else if segue.identifier == "showQuizFromLessonSegue",
                  let dest = segue.destination as? QuizViewController {
            dest.viewModel.configureLocalQuiz(category: category, questionCount: 5, timeLimitMinutes: 3)
        }
    }
}

