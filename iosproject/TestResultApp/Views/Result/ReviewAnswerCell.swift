import UIKit

final class ReviewAnswerCell: UITableViewCell {
    static let reuseIdentifier = "ReviewAnswerCell"

    private let statusBadge = UILabel()
    private let questionLabel = UILabel()
    private let answerDetailLabel = UILabel()
    private let explanationLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }

    private func setupCell() {
        selectionStyle = .none

        statusBadge.font = .systemFont(ofSize: 12, weight: .bold)

        questionLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        questionLabel.numberOfLines = 0

        answerDetailLabel.font = .preferredFont(forTextStyle: .footnote)
        answerDetailLabel.numberOfLines = 0

        explanationLabel.font = .preferredFont(forTextStyle: .caption1)
        explanationLabel.textColor = .secondaryLabel
        explanationLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [
            statusBadge, questionLabel, answerDetailLabel, explanationLabel
        ])
        stack.axis = .vertical
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    func configure(question: Question, selectedIndex: Int?) {
        let correctAnswer = question.options[question.correctAnswerIndex]
        if let selected = selectedIndex {
            let chosenText = question.options[selected]
            if selected == question.correctAnswerIndex {
                statusBadge.text = "✅ Correct"
                statusBadge.textColor = .systemGreen
                answerDetailLabel.text = "Your Answer: \(chosenText)"
                answerDetailLabel.textColor = .systemGreen
            } else {
                statusBadge.text = "❌ Incorrect"
                statusBadge.textColor = .systemRed
                answerDetailLabel.text = "Your Answer: \(chosenText)\nCorrect Answer: \(correctAnswer)"
                answerDetailLabel.textColor = .label
            }
        } else {
            statusBadge.text = "⚪️ Skipped"
            statusBadge.textColor = .systemOrange
            answerDetailLabel.text = "Correct Answer: \(correctAnswer)"
            answerDetailLabel.textColor = .label
        }

        questionLabel.text = question.text
        explanationLabel.text = "Concept: \(question.explanation)"
    }
}

