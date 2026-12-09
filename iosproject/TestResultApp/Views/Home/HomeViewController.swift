import UIKit

final class HomeViewController: UIViewController {
    private let viewModel = HomeViewModel()

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    // Status Card Views
    private let greetingLabel = UILabel()
    private let levelLabel = UILabel()
    private let xpProgressView = UIProgressView(progressViewStyle: .default)
    private let xpDetailLabel = UILabel()
    private let streakLabel = UILabel()

    // Weak Topic Card Views
    private let weakTopicTitleLabel = UILabel()
    private let weakTopicDetailLabel = UILabel()
    private var recommendedCategory: QuizCategory = .iosSwift

    // Quick Practice Config Controls
    private let difficultySegmented = UISegmentedControl(items: ["All", "Easy", "Medium", "Hard"])
    private let countSlider = UISlider()
    private let countValueLabel = UILabel()
    private let blitzSwitch = UISwitch()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.subviews.forEach { $0.removeFromSuperview() }
        title = "Dashboard"
        setupNavigationBar()
        setupUI()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshData),
            name: .userProfileDidChange,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshData),
            name: .historyDidChange,
            object: nil
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshData()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupNavigationBar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "info.circle"),
            style: .plain,
            target: self,
            action: #selector(showRewardRules)
        )
        navigationItem.rightBarButtonItem?.accessibilityLabel = "View Reward Rules"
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

        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24)
        ])

        contentStack.addArrangedSubview(buildStatusCard())
        contentStack.addArrangedSubview(buildWeakTopicCard())
        contentStack.addArrangedSubview(buildQuickPracticeCard())
    }

    private func buildStatusCard() -> UIView {
        let card = makeCard(backgroundColor: .systemIndigo)

        greetingLabel.font = .systemFont(ofSize: 24, weight: .bold)
        greetingLabel.textColor = .white
        greetingLabel.adjustsFontForContentSizeCategory = true

        levelLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        levelLabel.textColor = .white.withAlphaComponent(0.92)

        xpProgressView.trackTintColor = .white.withAlphaComponent(0.25)
        xpProgressView.progressTintColor = .systemYellow
        xpProgressView.layer.cornerRadius = 4
        xpProgressView.clipsToBounds = true
        xpProgressView.heightAnchor.constraint(equalToConstant: 8).isActive = true

        xpDetailLabel.font = .systemFont(ofSize: 13, weight: .medium)
        xpDetailLabel.textColor = .white.withAlphaComponent(0.88)

        streakLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        streakLabel.textColor = .systemYellow

        let stack = UIStackView(arrangedSubviews: [
            greetingLabel, levelLabel, xpProgressView, xpDetailLabel, streakLabel
        ])
        stack.axis = .vertical
        stack.spacing = 8
        embed(stack, in: card)
        return card
    }

    private func buildWeakTopicCard() -> UIView {
        let card = makeCard(backgroundColor: .secondarySystemGroupedBackground)

        let badgeLabel = UILabel()
        badgeLabel.text = "RECOMMENDED NEXT STEP"
        badgeLabel.font = .systemFont(ofSize: 11, weight: .bold)
        badgeLabel.textColor = .systemOrange

        weakTopicTitleLabel.font = .systemFont(ofSize: 19, weight: .bold)
        weakTopicTitleLabel.textColor = .label
        weakTopicTitleLabel.numberOfLines = 0

        weakTopicDetailLabel.font = .preferredFont(forTextStyle: .subheadline)
        weakTopicDetailLabel.textColor = .secondaryLabel
        weakTopicDetailLabel.numberOfLines = 0

        let startButton = UIButton(type: .system)
        startButton.setTitle("Start Recommended Quiz", for: .normal)
        startButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        startButton.backgroundColor = .systemOrange
        startButton.setTitleColor(.white, for: .normal)
        startButton.layer.cornerRadius = 10
        startButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
        startButton.addTarget(self, action: #selector(startRecommendedTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [
            badgeLabel, weakTopicTitleLabel, weakTopicDetailLabel, startButton
        ])
        stack.axis = .vertical
        stack.spacing = 8
        stack.setCustomSpacing(12, after: weakTopicDetailLabel)
        embed(stack, in: card)
        return card
    }

    private func buildQuickPracticeCard() -> UIView {
        let card = makeCard(backgroundColor: .secondarySystemGroupedBackground)

        let heading = UILabel()
        heading.text = "Custom Mixed Practice"
        heading.font = .systemFont(ofSize: 18, weight: .bold)

        let diffLabel = UILabel()
        diffLabel.text = "Difficulty Filter"
        diffLabel.font = .preferredFont(forTextStyle: .subheadline)
        diffLabel.textColor = .secondaryLabel

        difficultySegmented.selectedSegmentIndex = 0
        difficultySegmented.accessibilityLabel = "Quiz difficulty filter"

        let countHeader = UIStackView()
        countHeader.axis = .horizontal
        countHeader.distribution = .equalSpacing

        let countTitle = UILabel()
        countTitle.text = "Questions"
        countTitle.font = .preferredFont(forTextStyle: .subheadline)
        countTitle.textColor = .secondaryLabel

        countValueLabel.text = "5 Questions"
        countValueLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        countValueLabel.textColor = .systemIndigo

        countHeader.addArrangedSubview(countTitle)
        countHeader.addArrangedSubview(countValueLabel)

        countSlider.minimumValue = 3
        countSlider.maximumValue = 15
        countSlider.value = 5
        countSlider.tintColor = .systemIndigo
        countSlider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)
        countSlider.accessibilityLabel = "Number of questions"

        let blitzRow = UIStackView()
        blitzRow.axis = .horizontal
        blitzRow.alignment = .center
        blitzRow.distribution = .equalSpacing

        let blitzLabel = UILabel()
        blitzLabel.text = "3-Heart Blitz Mode"
        blitzLabel.font = .preferredFont(forTextStyle: .subheadline)
        blitzSwitch.onTintColor = .systemPink
        blitzSwitch.accessibilityLabel = "Toggle 3-Heart Blitz Mode"

        blitzRow.addArrangedSubview(blitzLabel)
        blitzRow.addArrangedSubview(blitzSwitch)

        let launchButton = UIButton(type: .system)
        launchButton.setTitle("Launch Mixed Quiz", for: .normal)
        launchButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        launchButton.backgroundColor = .systemIndigo
        launchButton.setTitleColor(.white, for: .normal)
        launchButton.layer.cornerRadius = 12
        launchButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        launchButton.addTarget(self, action: #selector(launchCustomQuizTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [
            heading, diffLabel, difficultySegmented, countHeader, countSlider, blitzRow, launchButton
        ])
        stack.axis = .vertical
        stack.spacing = 10
        stack.setCustomSpacing(14, after: blitzRow)
        embed(stack, in: card)
        return card
    }

    @objc private func refreshData() {
        greetingLabel.text = viewModel.greetingText
        levelLabel.text = viewModel.levelBadgeText
        xpProgressView.setProgress(viewModel.levelProgress, animated: true)
        xpDetailLabel.text = viewModel.xpSummaryText
        streakLabel.text = "🔥 \(viewModel.streakSummaryText)"

        let rec = viewModel.weakTopicRecommendation
        recommendedCategory = rec.category
        weakTopicTitleLabel.text = rec.category.title
        weakTopicDetailLabel.text = rec.detailText
    }

    @objc private func sliderChanged() {
        let count = Int(countSlider.value.rounded())
        countSlider.value = Float(count)
        countValueLabel.text = "\(count) Questions"
    }

    @objc private func showRewardRules() {
        let alert = UIAlertController(
            title: "Gamification Rules",
            message: viewModel.rewardRulesMessage,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Got It", style: .default))
        present(alert, animated: true)
    }

    @objc private func startRecommendedTapped() {
        SoundFeedbackService.shared.playSelectionTap()
        performSegue(withIdentifier: "showQuizFromHomeSegue", sender: (recommendedCategory, 5, Difficulty?.none, false))
    }

    @objc private func launchCustomQuizTapped() {
        SoundFeedbackService.shared.playSelectionTap()
        let count = Int(countSlider.value.rounded())
        let difficulty: Difficulty?
        switch difficultySegmented.selectedSegmentIndex {
        case 1: difficulty = .easy
        case 2: difficulty = .medium
        case 3: difficulty = .hard
        default: difficulty = nil
        }
        performSegue(withIdentifier: "showQuizFromHomeSegue", sender: (QuizCategory.quickQuiz, count, difficulty, blitzSwitch.isOn))
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showQuizFromHomeSegue",
           let dest = segue.destination as? QuizViewController,
           let config = sender as? (QuizCategory, Int, Difficulty?, Bool) {
            dest.viewModel.configureLocalQuiz(
                category: config.0,
                questionCount: config.1,
                difficulty: config.2,
                timeLimitMinutes: 3,
                blitzMode: config.3
            )
        }
    }

    // MARK: - Helpers
    private func makeCard(backgroundColor: UIColor) -> UIView {
        let view = UIView()
        view.backgroundColor = backgroundColor
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.06
        view.layer.shadowRadius = 8
        view.layer.shadowOffset = CGSize(width: 0, height: 3)
        return view
    }

    private func embed(_ subview: UIView, in container: UIView) {
        subview.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(subview)
        NSLayoutConstraint.activate([
            subview.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            subview.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            subview.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            subview.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16)
        ])
    }
}

