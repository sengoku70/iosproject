import UIKit

final class TopicsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private let viewModel = TopicsViewModel()
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.subviews.forEach { $0.removeFromSuperview() }
        title = "Learning Topics"
        setupTableView()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reloadList),
            name: .historyDidChange,
            object: nil
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupTableView() {
        view.backgroundColor = .systemGroupedBackground
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(TopicTableViewCell.self, forCellReuseIdentifier: TopicTableViewCell.reuseIdentifier)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 100

        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    @objc private func reloadList() {
        tableView.reloadData()
    }

    // MARK: - UITableViewDataSource
    func numberOfSections(in tableView: UITableView) -> Int {
        viewModel.numberOfSections
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.categories(in: section).count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        viewModel.section(at: section)?.headerTitle
    }

    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        viewModel.section(at: section)?.footerTitle
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: TopicTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? TopicTableViewCell else {
            return UITableViewCell()
        }

        let categories = viewModel.categories(in: indexPath.section)
        let category = categories[indexPath.row]
        cell.configure(
            with: category,
            statusText: viewModel.statusText(for: category),
            mastery: viewModel.masteryProgress(for: category)
        )
        return cell
    }

    // MARK: - UITableViewDelegate
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        SoundFeedbackService.shared.playSelectionTap()
        let categories = viewModel.categories(in: indexPath.section)
        let category = categories[indexPath.row]
        performSegue(withIdentifier: "showLessonSegue", sender: category)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showLessonSegue",
           let dest = segue.destination as? LessonViewController,
           let category = sender as? QuizCategory {
            dest.category = category
        }
    }
}

