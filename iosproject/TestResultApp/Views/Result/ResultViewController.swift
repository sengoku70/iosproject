import UIKit

final class ResultViewController: UIViewController, UITableViewDataSource {
    var result: TestResult?
    var rewardOutcome: QuizRewardOutcome?

    private let progressRing = CircularProgressView()
    private let gradeTitleLabel = UILabel()
    private let rewardSummaryLabel = UILabel()
    private let filterSegmented = UISegmentedControl(items: ["All", "Incorrect", "Correct"])
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let doneButton = UIButton(type: .system)

    private var filteredItems: [(question: Question, selectedIndex: Int?)] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.subviews.forEach { $0.removeFromSuperview() }
        title = "Quiz Results"
        navigationItem.hidesBackButton = true
        setupNavigationBar()
        setupUI()
        populateResult()
    }

    private func setupNavigationBar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .action,
            target: self,
            action: #selector(shareResult)
        )
        navigationItem.rightBarButtonItem?.accessibilityLabel = "Share Quiz Result"
    }

    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground

        let headerContainer = UIView()
        headerContainer.translatesAutoresizingMaskIntoConstraints = false

        progressRing.translatesAutoresizingMaskIntoConstraints = false
        progressRing.widthAnchor.constraint(equalToConstant: 130).isActive = true
        progressRing.heightAnchor.constraint(equalToConstant: 130).isActive = true

        gradeTitleLabel.font = .systemFont(ofSize: 22, weight: .bold)
        gradeTitleLabel.textAlignment = .center

        rewardSummaryLabel.font = .preferredFont(forTextStyle: .subheadline)
        rewardSummaryLabel.textColor = .systemIndigo
        rewardSummaryLabel.textAlignment = .center
        rewardSummaryLabel.numberOfLines = 0

        filterSegmented.selectedSegmentIndex = 0
        filterSegmented.addTarget(self, action: #selector(filterChanged), for: .valueChanged)

        let headerStack = UIStackView(arrangedSubviews: [
            progressRing, gradeTitleLabel, rewardSummaryLabel, filterSegmented
        ])
        headerStack.axis = .vertical
        headerStack.alignment = .center
        headerStack.spacing = 10
        headerStack.translatesAutoresizingMaskIntoConstraints = false

        filterSegmented.widthAnchor.constraint(equalTo: headerStack.widthAnchor).isActive = true

        headerContainer.addSubview(headerStack)
        NSLayoutConstraint.activate([
            headerStack.topAnchor.constraint(equalTo: headerContainer.topAnchor, constant: 12),
            headerStack.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor, constant: 16),
            headerStack.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor, constant: -16),
            headerStack.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: -8)
        ])

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.register(ReviewAnswerCell.self, forCellReuseIdentifier: ReviewAnswerCell.reuseIdentifier)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 120

        doneButton.setTitle("Back to Dashboard", for: .normal)
        doneButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        doneButton.backgroundColor = .systemIndigo
        doneButton.setTitleColor(.white, for: .normal)
        doneButton.layer.cornerRadius = 12
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)

        view.addSubview(headerContainer)
        view.addSubview(tableView)
        view.addSubview(doneButton)

        NSLayoutConstraint.activate([
            headerContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerContainer.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            headerContainer.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),

            tableView.topAnchor.constraint(equalTo: headerContainer.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: doneButton.topAnchor, constant: -10),

            doneButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            doneButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            doneButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            doneButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    private func populateResult() {
        guard let result = result else { return }

        progressRing.configure(percentage: result.scorePercentage, grade: result.grade)
        gradeTitleLabel.text = "\(result.grade.title) (\(result.correctAnswers)/\(result.totalQuestions))"

        var rewardParts = ["+\(result.xpEarned) XP Earned", "Time: \(result.formattedDuration)"]
        if result.maxCombo >= 3 {
            rewardParts.append("Best Combo: \(result.maxCombo)x")
        }
        if let outcome = rewardOutcome {
            if outcome.didLevelUp {
                rewardParts.append("🎉 Level Up → Lv.\(outcome.newLevel)!")
            }
            if !outcome.newlyUnlockedBadges.isEmpty {
                let badgeNames = outcome.newlyUnlockedBadges.map(\.title).joined(separator: ", ")
                rewardParts.append("🏅 Unlocked: \(badgeNames)")
            }
        }
        rewardSummaryLabel.text = rewardParts.joined(separator: "  •  ")
        applyFilter()
    }

    @objc private func filterChanged() {
        applyFilter()
    }

    private func applyFilter() {
        guard let result = result else { return }
        let allItems: [(question: Question, selectedIndex: Int?)] = result.questions.enumerated().map { idx, q in
            (q, result.userAnswers[idx])
        }

        switch filterSegmented.selectedSegmentIndex {
        case 1:
            filteredItems = allItems.filter { item in
                guard let chosen = item.selectedIndex else { return true }
                return chosen != item.question.correctAnswerIndex
            }
        case 2:
            filteredItems = allItems.filter { item in
                item.selectedIndex == item.question.correctAnswerIndex
            }
        default:
            filteredItems = allItems
        }
        tableView.reloadData()
    }

    @objc private func shareResult() {
        guard let summary = result?.shareableSummary else { return }
        let activityVC = UIActivityViewController(activityItems: [summary], applicationActivities: nil)
        present(activityVC, animated: true)
    }

    @objc private func doneTapped() {
        navigationController?.popToRootViewController(animated: true)
    }

    // MARK: - UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filteredItems.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        "Answer Breakdown (\(filteredItems.count))"
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ReviewAnswerCell.reuseIdentifier,
            for: indexPath
        ) as? ReviewAnswerCell else {
            return UITableViewCell()
        }
        let item = filteredItems[indexPath.row]
        cell.configure(question: item.question, selectedIndex: item.selectedIndex)
        return cell
    }
}

