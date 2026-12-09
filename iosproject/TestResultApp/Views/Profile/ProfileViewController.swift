import UIKit

final class ProfileViewController: UIViewController,
                                   UICollectionViewDataSource,
                                   UICollectionViewDelegateFlowLayout,
                                   UITableViewDataSource,
                                   UITableViewDelegate {

    private let viewModel = ProfileViewModel()

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let nameLabel = UILabel()
    private let levelStatsLabel = UILabel()
    private let summaryStatsLabel = UILabel()
    private let soundSwitch = UISwitch()

    private var badgesCollectionView: UICollectionView!
    private let historyTableView = UITableView(frame: .zero, style: .insetGrouped)
    private var historyHeightConstraint: NSLayoutConstraint!

    override func viewDidLoad() {
        super.viewDidLoad()
        view.subviews.forEach { $0.removeFromSuperview() }
        title = "Profile"
        setupNavigationBar()
        setupUI()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reloadProfile),
            name: .userProfileDidChange,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reloadProfile),
            name: .historyDidChange,
            object: nil
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadProfile()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupNavigationBar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Log Out",
            style: .plain,
            target: self,
            action: #selector(confirmLogout)
        )
        navigationItem.rightBarButtonItem?.tintColor = .systemRed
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

        contentStack.addArrangedSubview(buildProfileHeaderCard())
        contentStack.addArrangedSubview(buildSettingsCard())
        contentStack.addArrangedSubview(buildBadgesSection())
        contentStack.addArrangedSubview(buildHistorySection())
    }

    private func buildProfileHeaderCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 16

        let avatar = UIImageView(image: UIImage(systemName: "person.crop.circle.fill"))
        avatar.tintColor = .systemIndigo
        avatar.contentMode = .scaleAspectFit
        avatar.widthAnchor.constraint(equalToConstant: 56).isActive = true
        avatar.heightAnchor.constraint(equalToConstant: 56).isActive = true

        nameLabel.font = .systemFont(ofSize: 20, weight: .bold)
        levelStatsLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        levelStatsLabel.textColor = .systemIndigo
        summaryStatsLabel.font = .preferredFont(forTextStyle: .footnote)
        summaryStatsLabel.textColor = .secondaryLabel

        let textStack = UIStackView(arrangedSubviews: [nameLabel, levelStatsLabel, summaryStatsLabel])
        textStack.axis = .vertical
        textStack.spacing = 4

        let row = UIStackView(arrangedSubviews: [avatar, textStack])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 12
        row.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(row)

        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        return card
    }

    private func buildSettingsCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 16

        let soundRow = UIStackView()
        soundRow.axis = .horizontal
        soundRow.alignment = .center
        soundRow.distribution = .equalSpacing

        let soundLabel = UILabel()
        soundLabel.text = "Quiz Sound Effects"
        soundLabel.font = .preferredFont(forTextStyle: .body)

        soundSwitch.onTintColor = .systemIndigo
        soundSwitch.addTarget(self, action: #selector(soundToggled), for: .valueChanged)

        soundRow.addArrangedSubview(soundLabel)
        soundRow.addArrangedSubview(soundSwitch)

        let mapButton = UIButton(type: .system)
        var config = UIButton.Configuration.tinted()
        config.title = "Open Campus Study Spots (MapKit)"
        config.image = UIImage(systemName: "map.fill")
        config.imagePadding = 8
        config.baseBackgroundColor = .systemTeal
        config.baseForegroundColor = .systemTeal
        config.cornerStyle = .medium
        mapButton.configuration = config
        mapButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
        mapButton.addTarget(self, action: #selector(openStudyMapTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [soundRow, mapButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14)
        ])
        return card
    }

    private func buildBadgesSection() -> UIView {
        let container = UIView()

        let heading = UILabel()
        heading.text = "Achievement Badges (Tap for Details)"
        heading.font = .systemFont(ofSize: 17, weight: .bold)
        heading.translatesAutoresizingMaskIntoConstraints = false

        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 10
        layout.minimumLineSpacing = 10

        badgesCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        badgesCollectionView.backgroundColor = .clear
        badgesCollectionView.isScrollEnabled = false
        badgesCollectionView.dataSource = self
        badgesCollectionView.delegate = self
        badgesCollectionView.register(
            BadgeCollectionViewCell.self,
            forCellWithReuseIdentifier: BadgeCollectionViewCell.reuseIdentifier
        )
        badgesCollectionView.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(heading)
        container.addSubview(badgesCollectionView)

        NSLayoutConstraint.activate([
            heading.topAnchor.constraint(equalTo: container.topAnchor),
            heading.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            heading.trailingAnchor.constraint(equalTo: container.trailingAnchor),

            badgesCollectionView.topAnchor.constraint(equalTo: heading.bottomAnchor, constant: 10),
            badgesCollectionView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            badgesCollectionView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            badgesCollectionView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            badgesCollectionView.heightAnchor.constraint(equalToConstant: 230)
        ])
        return container
    }

    private func buildHistorySection() -> UIView {
        let container = UIView()

        let heading = UILabel()
        heading.text = "Quiz History (SQLite Saved)"
        heading.font = .systemFont(ofSize: 17, weight: .bold)
        heading.translatesAutoresizingMaskIntoConstraints = false

        historyTableView.translatesAutoresizingMaskIntoConstraints = false
        historyTableView.isScrollEnabled = false
        historyTableView.dataSource = self
        historyTableView.delegate = self
        historyTableView.register(HistoryCell.self, forCellReuseIdentifier: HistoryCell.reuseIdentifier)
        historyTableView.rowHeight = 64

        historyHeightConstraint = historyTableView.heightAnchor.constraint(equalToConstant: 120)
        historyHeightConstraint.isActive = true

        container.addSubview(heading)
        container.addSubview(historyTableView)

        NSLayoutConstraint.activate([
            heading.topAnchor.constraint(equalTo: container.topAnchor),
            heading.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            heading.trailingAnchor.constraint(equalTo: container.trailingAnchor),

            historyTableView.topAnchor.constraint(equalTo: heading.bottomAnchor, constant: 8),
            historyTableView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: -16),
            historyTableView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: 16),
            historyTableView.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        return container
    }

    @objc private func reloadProfile() {
        if let user = viewModel.user {
            nameLabel.text = user.displayName + (user.isGuest ? " (Guest)" : "")
            levelStatsLabel.text = "Level \(user.level) • \(user.xp) XP • 🔥 \(user.streakDays)d Streak"
            soundSwitch.isOn = user.soundEnabled
        }
        summaryStatsLabel.text = viewModel.statsSummary

        let rows = max(1, viewModel.historyResults.count)
        historyHeightConstraint.constant = CGFloat(rows * 64 + 32)

        badgesCollectionView.reloadData()
        historyTableView.reloadData()
    }

    @objc private func soundToggled() {
        viewModel.setSoundEnabled(soundSwitch.isOn)
    }

    @objc private func openStudyMapTapped() {
        performSegue(withIdentifier: "showStudyMapSegue", sender: nil)
    }

    @objc private func confirmLogout() {
        let sheet = UIAlertController(
            title: "Log Out",
            message: "Your progress is safely saved in SQLite. Return to the Sign In screen?",
            preferredStyle: .actionSheet
        )
        sheet.addAction(UIAlertAction(title: "Log Out", style: .destructive) { _ in
            self.viewModel.logout()
            SceneDelegate.current?.switchToLogin()
        })
        sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        if let popover = sheet.popoverPresentationController {
            popover.barButtonItem = navigationItem.rightBarButtonItem
        }
        present(sheet, animated: true)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showHistoryResultSegue",
           let dest = segue.destination as? ResultViewController,
           let result = sender as? TestResult {
            dest.result = result
        }
    }

    // MARK: - UICollectionViewDataSource & FlowLayout
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.allBadges.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: BadgeCollectionViewCell.reuseIdentifier,
            for: indexPath
        ) as? BadgeCollectionViewCell else {
            return UICollectionViewCell()
        }
        let badge = viewModel.allBadges[indexPath.item]
        let unlocked = viewModel.user?.hasUnlocked(badge) ?? false
        cell.configure(badge: badge, unlocked: unlocked)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let badge = viewModel.allBadges[indexPath.item]
        let unlocked = viewModel.user?.hasUnlocked(badge) ?? false
        let alert = UIAlertController(
            title: badge.title + (unlocked ? " (Unlocked)" : " (Locked)"),
            message: "\(badge.description)\n\nReward: +\(badge.bonusXP) XP",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let totalSpacing: CGFloat = 30
        let width = floor((collectionView.bounds.width - totalSpacing) / 4.0)
        return CGSize(width: max(width, 72), height: 108)
    }

    // MARK: - UITableViewDataSource & Delegate (SQLite History)
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        max(1, viewModel.historyResults.count)
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if viewModel.historyResults.isEmpty {
            let emptyCell = UITableViewCell(style: .default, reuseIdentifier: "EmptyHistoryCell")
            emptyCell.textLabel?.text = "No quizzes completed yet. Take a quiz to see history!"
            emptyCell.textLabel?.textColor = .secondaryLabel
            emptyCell.textLabel?.font = .preferredFont(forTextStyle: .footnote)
            emptyCell.textLabel?.numberOfLines = 0
            emptyCell.selectionStyle = .none
            return emptyCell
        }

        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: HistoryCell.reuseIdentifier,
            for: indexPath
        ) as? HistoryCell else {
            return UITableViewCell()
        }
        cell.configure(with: viewModel.historyResults[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard indexPath.row < viewModel.historyResults.count else { return }
        let selectedResult = viewModel.historyResults[indexPath.row]
        performSegue(withIdentifier: "showHistoryResultSegue", sender: selectedResult)
    }

    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        !viewModel.historyResults.isEmpty
    }

    func tableView(
        _ tableView: UITableView,
        commit editingStyle: UITableViewCell.EditingStyle,
        forRowAt indexPath: IndexPath
    ) {
        if editingStyle == .delete {
            viewModel.deleteHistory(at: indexPath.row)
        }
    }
}

