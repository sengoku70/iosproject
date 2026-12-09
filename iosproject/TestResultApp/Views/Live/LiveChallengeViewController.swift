import UIKit

final class LiveChallengeViewController: UIViewController, UITableViewDataSource {
    private let viewModel = LiveChallengeViewModel()

    private let modeSegmented = UISegmentedControl(items: ["Live Web Quiz", "Leaderboard"])
    private let apiContainer = UIView()
    private let statusLabel = UILabel()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let fetchButton = UIButton(type: .system)
    private let offlineFallbackButton = UIButton(type: .system)

    private let leaderboardTableView = UITableView(frame: .zero, style: .insetGrouped)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.subviews.forEach { $0.removeFromSuperview() }
        title = "Live Hub"
        setupUI()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshLeaderboard),
            name: .userProfileDidChange,
            object: nil
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshLeaderboard()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground

        modeSegmented.selectedSegmentIndex = 0
        modeSegmented.translatesAutoresizingMaskIntoConstraints = false
        modeSegmented.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        view.addSubview(modeSegmented)

        apiContainer.translatesAutoresizingMaskIntoConstraints = false
        leaderboardTableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(apiContainer)
        view.addSubview(leaderboardTableView)

        NSLayoutConstraint.activate([
            modeSegmented.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            modeSegmented.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            modeSegmented.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),

            apiContainer.topAnchor.constraint(equalTo: modeSegmented.bottomAnchor, constant: 12),
            apiContainer.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            apiContainer.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            apiContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            leaderboardTableView.topAnchor.constraint(equalTo: modeSegmented.bottomAnchor, constant: 8),
            leaderboardTableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            leaderboardTableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            leaderboardTableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])

        setupAPIContainer()
        setupLeaderboard()
        updateVisiblePane()
    }

    private func setupAPIContainer() {
        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 16
        card.translatesAutoresizingMaskIntoConstraints = false
        apiContainer.addSubview(card)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: apiContainer.topAnchor, constant: 12),
            card.leadingAnchor.constraint(equalTo: apiContainer.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: apiContainer.trailingAnchor, constant: -16)
        ])

        let icon = UIImageView(image: UIImage(systemName: "globe.badge.chevron.backward"))
        icon.tintColor = .systemIndigo
        icon.contentMode = .scaleAspectFit
        icon.heightAnchor.constraint(equalToConstant: 56).isActive = true

        let heading = UILabel()
        heading.text = "Live Web Service Challenge"
        heading.font = .systemFont(ofSize: 21, weight: .bold)
        heading.textAlignment = .center

        let desc = UILabel()
        desc.text = "Fetches 5 live Computer Science questions from Open Trivia DB via URLSession. Awards +20 Bonus XP and unlocks the API Explorer badge!"
        desc.font = .preferredFont(forTextStyle: .subheadline)
        desc.textColor = .secondaryLabel
        desc.textAlignment = .center
        desc.numberOfLines = 0

        activityIndicator.hidesWhenStopped = true
        activityIndicator.color = .systemIndigo

        statusLabel.font = .preferredFont(forTextStyle: .footnote)
        statusLabel.textColor = .secondaryLabel
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusLabel.text = "Endpoint: opentdb.com/api.php (JSON)"

        fetchButton.setTitle("Fetch Live Questions & Play", for: .normal)
        fetchButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        fetchButton.backgroundColor = .systemIndigo
        fetchButton.setTitleColor(.white, for: .normal)
        fetchButton.layer.cornerRadius = 12
        fetchButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        fetchButton.addTarget(self, action: #selector(fetchTapped), for: .touchUpInside)

        offlineFallbackButton.setTitle("Use Offline Practice Set Instead", for: .normal)
        offlineFallbackButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        offlineFallbackButton.setTitleColor(.systemIndigo, for: .normal)
        offlineFallbackButton.isHidden = true
        offlineFallbackButton.addTarget(self, action: #selector(offlineFallbackTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [
            icon, heading, desc, activityIndicator, statusLabel, fetchButton, offlineFallbackButton
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])
    }

    private func setupLeaderboard() {
        leaderboardTableView.dataSource = self
        leaderboardTableView.register(LeaderboardCell.self, forCellReuseIdentifier: LeaderboardCell.reuseIdentifier)
        leaderboardTableView.rowHeight = UITableView.automaticDimension
        leaderboardTableView.estimatedRowHeight = 64
    }

    @objc private func segmentChanged() {
        updateVisiblePane()
    }

    private func updateVisiblePane() {
        let isAPI = modeSegmented.selectedSegmentIndex == 0
        apiContainer.isHidden = !isAPI
        leaderboardTableView.isHidden = isAPI
    }

    @objc private func refreshLeaderboard() {
        viewModel.refreshLeaderboard()
        leaderboardTableView.reloadData()
    }

    @objc private func fetchTapped() {
        SoundFeedbackService.shared.playSelectionTap()
        Task {
            await viewModel.fetchLiveTrivia { [weak self] state in
                self?.renderAPIState(state)
            }
        }
    }

    private func renderAPIState(_ state: LiveChallengeState) {
        switch state {
        case .idle:
            activityIndicator.stopAnimating()
            fetchButton.isEnabled = true
            offlineFallbackButton.isHidden = true
        case .loading:
            activityIndicator.startAnimating()
            fetchButton.isEnabled = false
            fetchButton.setTitle("Fetching from Web Service...", for: .normal)
            statusLabel.textColor = .secondaryLabel
            statusLabel.text = "Connecting to Open Trivia DB..."
            offlineFallbackButton.isHidden = true
        case .loaded(let questions):
            activityIndicator.stopAnimating()
            fetchButton.isEnabled = true
            fetchButton.setTitle("Fetch Live Questions & Play", for: .normal)
            statusLabel.textColor = .systemGreen
            statusLabel.text = "Loaded \(questions.count) live questions!"
            performSegue(withIdentifier: "showQuizFromLiveSegue", sender: questions)
        case .error(let message):
            activityIndicator.stopAnimating()
            fetchButton.isEnabled = true
            fetchButton.setTitle("Retry Web Service", for: .normal)
            statusLabel.textColor = .systemRed
            statusLabel.text = message
            offlineFallbackButton.isHidden = false
        }
    }

    @objc private func offlineFallbackTapped() {
        let fallback = viewModel.offlineFallbackQuestions()
        performSegue(withIdentifier: "showQuizFromLiveSegue", sender: fallback)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showQuizFromLiveSegue",
           let dest = segue.destination as? QuizViewController,
           let questions = sender as? [Question] {
            dest.viewModel.configureLiveQuiz(questions: questions)
        }
    }

    // MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.leaderboard.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        "Learner Rankings"
    }

    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        "Note: Peer entries marked (Sample) represent local benchmark data combined with your live XP."
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: LeaderboardCell.reuseIdentifier,
            for: indexPath
        ) as? LeaderboardCell else {
            return UITableViewCell()
        }
        cell.configure(with: viewModel.leaderboard[indexPath.row])
        return cell
    }
}

