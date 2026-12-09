import UIKit

final class QuizViewController: UIViewController {
    let viewModel = QuizViewModel()

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let progressLabel = UILabel()
    private let timerLabel = UILabel()
    private let heartsLabel = UILabel()
    private let comboLabel = UILabel()
    private let progressView = UIProgressView(progressViewStyle: .default)

    private let difficultyPill = UILabel()
    private let questionLabel = UILabel()
    private let optionsStack = UIStackView()
    private var optionButtons: [UIButton] = []

    private let explanationCard = UIView()
    private let explanationTextView = UITextView()
    private let nextButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.subviews.forEach { $0.removeFromSuperview() }
        title = viewModel.isLiveChallenge ? "Live Trivia" : viewModel.category.title
        setupNavigationBar()
        setupUI()
        bindTimer()
        renderCurrentQuestion()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isMovingFromParent {
            viewModel.stopTimer()
        }
    }

    private func setupNavigationBar() {
        navigationItem.hidesBackButton = true
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Quit",
            style: .plain,
            target: self,
            action: #selector(confirmQuit)
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "lightbulb.fill"),
            style: .plain,
            target: self,
            action: #selector(showHint)
        )
        navigationItem.rightBarButtonItem?.accessibilityLabel = "Show Question Hint"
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
        contentStack.spacing = 14
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 14),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24)
        ])

        // Top HUD Row
        let hudRow = UIStackView(arrangedSubviews: [progressLabel, heartsLabel, timerLabel])
        hudRow.axis = .horizontal
        hudRow.distribution = .equalSpacing

        progressLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        progressLabel.textColor = .secondaryLabel

        heartsLabel.font = .systemFont(ofSize: 15, weight: .bold)
        heartsLabel.isHidden = !viewModel.isBlitzMode

        timerLabel.font = .monospacedDigitSystemFont(ofSize: 15, weight: .bold)
        timerLabel.textColor = .systemIndigo
        timerLabel.isHidden = !viewModel.isTimed

        progressView.tintColor = .systemIndigo
        progressView.trackTintColor = .systemGray5
        progressView.layer.cornerRadius = 3
        progressView.clipsToBounds = true

        comboLabel.font = .systemFont(ofSize: 13, weight: .bold)
        comboLabel.textColor = .systemOrange

        // Question Card
        let questionCard = UIView()
        questionCard.backgroundColor = .secondarySystemGroupedBackground
        questionCard.layer.cornerRadius = 16

        difficultyPill.font = .systemFont(ofSize: 12, weight: .bold)
        difficultyPill.textColor = .white
        difficultyPill.textAlignment = .center
        difficultyPill.layer.cornerRadius = 8
        difficultyPill.clipsToBounds = true
        difficultyPill.widthAnchor.constraint(greaterThanOrEqualToConstant: 70).isActive = true
        difficultyPill.heightAnchor.constraint(equalToConstant: 24).isActive = true

        let pillContainer = UIStackView(arrangedSubviews: [difficultyPill, UIView()])
        pillContainer.axis = .horizontal

        questionLabel.font = .systemFont(ofSize: 19, weight: .semibold)
        questionLabel.numberOfLines = 0
        questionLabel.adjustsFontForContentSizeCategory = true

        let qStack = UIStackView(arrangedSubviews: [pillContainer, questionLabel])
        qStack.axis = .vertical
        qStack.spacing = 10
        qStack.translatesAutoresizingMaskIntoConstraints = false
        questionCard.addSubview(qStack)
        NSLayoutConstraint.activate([
            qStack.topAnchor.constraint(equalTo: questionCard.topAnchor, constant: 16),
            qStack.leadingAnchor.constraint(equalTo: questionCard.leadingAnchor, constant: 16),
            qStack.trailingAnchor.constraint(equalTo: questionCard.trailingAnchor, constant: -16),
            qStack.bottomAnchor.constraint(equalTo: questionCard.bottomAnchor, constant: -16)
        ])

        optionsStack.axis = .vertical
        optionsStack.spacing = 10

        // Explanation Card
        explanationCard.backgroundColor = .systemIndigo.withAlphaComponent(0.08)
        explanationCard.layer.cornerRadius = 14
        explanationCard.isHidden = true

        let expTitle = UILabel()
        expTitle.text = "Key Concept & Explanation"
        expTitle.font = .systemFont(ofSize: 13, weight: .bold)
        expTitle.textColor = .systemIndigo

        explanationTextView.font = .preferredFont(forTextStyle: .subheadline)
        explanationTextView.backgroundColor = .clear
        explanationTextView.isEditable = false
        explanationTextView.isScrollEnabled = false
        explanationTextView.textContainerInset = .zero
        explanationTextView.textContainer.lineFragmentPadding = 0
        explanationTextView.adjustsFontForContentSizeCategory = true

        let expStack = UIStackView(arrangedSubviews: [expTitle, explanationTextView])
        expStack.axis = .vertical
        expStack.spacing = 6
        expStack.translatesAutoresizingMaskIntoConstraints = false
        explanationCard.addSubview(expStack)
        NSLayoutConstraint.activate([
            expStack.topAnchor.constraint(equalTo: explanationCard.topAnchor, constant: 12),
            expStack.leadingAnchor.constraint(equalTo: explanationCard.leadingAnchor, constant: 14),
            expStack.trailingAnchor.constraint(equalTo: explanationCard.trailingAnchor, constant: -14),
            expStack.bottomAnchor.constraint(equalTo: explanationCard.bottomAnchor, constant: -12)
        ])

        // Next / Finish Button
        nextButton.setTitle("Next Question", for: .normal)
        nextButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        nextButton.backgroundColor = .systemIndigo
        nextButton.setTitleColor(.white, for: .normal)
        nextButton.layer.cornerRadius = 12
        nextButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)

        contentStack.addArrangedSubview(hudRow)
        contentStack.addArrangedSubview(progressView)
        contentStack.addArrangedSubview(comboLabel)
        contentStack.addArrangedSubview(questionCard)
        contentStack.addArrangedSubview(optionsStack)
        contentStack.addArrangedSubview(explanationCard)
        contentStack.addArrangedSubview(nextButton)
    }

    private func bindTimer() {
        timerLabel.text = "⏱ \(viewModel.formattedTimeRemaining())"
        viewModel.onTimerTick = { [weak self] _ in
            guard let self = self else { return }
            self.timerLabel.text = "⏱ \(self.viewModel.formattedTimeRemaining())"
            self.timerLabel.textColor = self.viewModel.timeRemaining <= 20 ? .systemRed : .systemIndigo
        }
        viewModel.onTimeExpired = { [weak self] in
            self?.finishQuizAndShowResult(reason: "Time's Up!")
        }
    }

    private func renderCurrentQuestion() {
        guard let question = viewModel.currentQuestion else {
            let emptyAlert = UIAlertController(
                title: "No Questions Available",
                message: "Please try another category or check your connection.",
                preferredStyle: .alert
            )
            emptyAlert.addAction(UIAlertAction(title: "Back", style: .default) { _ in
                self.navigationController?.popViewController(animated: true)
            })
            present(emptyAlert, animated: true)
            return
        }

        progressLabel.text = "Question \(viewModel.currentIndex + 1) of \(viewModel.questions.count)"
        progressView.setProgress(viewModel.progress, animated: true)
        comboLabel.text = viewModel.comboLabelText
        heartsLabel.text = String(repeating: "❤️", count: viewModel.heartsRemaining)
            + String(repeating: "🤍", count: max(0, 3 - viewModel.heartsRemaining))

        difficultyPill.text = "  \(question.difficulty.rawValue)  "
        difficultyPill.backgroundColor = question.difficulty.color
        questionLabel.text = question.text

        explanationCard.isHidden = true
        explanationTextView.text = question.explanation

        nextButton.setTitle(viewModel.isLastQuestion ? "Finish & See Results" : "Next Question", for: .normal)

        optionsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        optionButtons.removeAll()

        let letters = ["A", "B", "C", "D"]
        for (idx, optionText) in question.options.enumerated() {
            let btn = UIButton(type: .system)
            btn.tag = idx
            var config = UIButton.Configuration.filled()
            config.title = "\(letters[safe: idx] ?? "•").  \(optionText)"
            config.baseBackgroundColor = .secondarySystemGroupedBackground
            config.baseForegroundColor = .label
            config.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 14, bottom: 14, trailing: 14)
            config.cornerStyle = .medium
            btn.configuration = config
            btn.contentHorizontalAlignment = .leading
            btn.titleLabel?.numberOfLines = 0
            btn.layer.borderWidth = 1.5
            btn.layer.borderColor = UIColor.systemGray4.cgColor
            btn.layer.cornerRadius = 12
            btn.addTarget(self, action: #selector(optionTapped(_:)), for: .touchUpInside)
            btn.accessibilityLabel = "Option \(letters[safe: idx] ?? ""): \(optionText)"

            optionsStack.addArrangedSubview(btn)
            optionButtons.append(btn)
        }
    }

    @objc private func optionTapped(_ sender: UIButton) {
        guard let question = viewModel.currentQuestion,
              let outcome = viewModel.submitSelection(sender.tag) else { return }

        comboLabel.text = viewModel.comboLabelText
        heartsLabel.text = String(repeating: "❤️", count: viewModel.heartsRemaining)
            + String(repeating: "🤍", count: max(0, 3 - viewModel.heartsRemaining))

        for btn in optionButtons {
            btn.isEnabled = false
            if btn.tag == question.correctAnswerIndex {
                btn.configuration?.baseBackgroundColor = UIColor.systemGreen.withAlphaComponent(0.18)
                btn.layer.borderColor = UIColor.systemGreen.cgColor
            } else if btn.tag == sender.tag && !outcome.isCorrect {
                btn.configuration?.baseBackgroundColor = UIColor.systemRed.withAlphaComponent(0.18)
                btn.layer.borderColor = UIColor.systemRed.cgColor
            }
        }

        explanationCard.isHidden = false

        if outcome.outOfHearts {
            nextButton.setTitle("Out of Hearts — View Results", for: .normal)
        }
    }

    @objc private func nextTapped() {
        // Input validation: ensure the learner selected an answer first
        guard viewModel.hasEvaluatedCurrentQuestion else {
            let alert = UIAlertController(
                title: "Select an Answer",
                message: "Please choose one of the options before continuing.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }

        if viewModel.isBlitzMode && viewModel.heartsRemaining == 0 {
            finishQuizAndShowResult(reason: nil)
            return
        }

        if viewModel.advanceToNextQuestion() {
            renderCurrentQuestion()
            scrollView.setContentOffset(.zero, animated: true)
        } else {
            finishQuizAndShowResult(reason: nil)
        }
    }

    @objc private func showHint() {
        let hintText = viewModel.currentQuestion?.hint ?? ""
        let alert = UIAlertController(
            title: "Hint",
            message: hintText.isEmpty ? "Think carefully about the core engineering trade-off." : hintText,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Got It", style: .default))
        present(alert, animated: true)
    }

    @objc private func confirmQuit() {
        let alert = UIAlertController(
            title: "Leave Quiz?",
            message: "Your current quiz progress will not be saved.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Continue Quiz", style: .cancel))
        alert.addAction(UIAlertAction(title: "Quit", style: .destructive) { _ in
            self.viewModel.stopTimer()
            self.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }

    private func finishQuizAndShowResult(reason: String?) {
        let finalized = viewModel.finalizeQuiz()
        if let reason = reason {
            let alert = UIAlertController(title: reason, message: "Your answers have been submitted.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "View Results", style: .default) { _ in
                self.performSegue(withIdentifier: "showResultSegue", sender: finalized)
            })
            present(alert, animated: true)
        } else {
            performSegue(withIdentifier: "showResultSegue", sender: finalized)
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showResultSegue",
           let dest = segue.destination as? ResultViewController,
           let payload = sender as? (result: TestResult, outcome: QuizRewardOutcome) {
            dest.result = payload.result
            dest.rewardOutcome = payload.outcome
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

