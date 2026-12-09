import UIKit

final class HistoryCell: UITableViewCell {
    static let reuseIdentifier = "HistoryCell"

    private let titleLabel = UILabel()
    private let dateLabel = UILabel()
    private let scoreLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }

    private func setupCell() {
        accessoryType = .disclosureIndicator

        titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        dateLabel.font = .preferredFont(forTextStyle: .caption1)
        dateLabel.textColor = .secondaryLabel

        let leftStack = UIStackView(arrangedSubviews: [titleLabel, dateLabel])
        leftStack.axis = .vertical
        leftStack.spacing = 2

        scoreLabel.font = .systemFont(ofSize: 15, weight: .bold)
        scoreLabel.setContentHuggingPriority(.required, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [leftStack, scoreLabel])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 10
        row.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            row.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
    }

    func configure(with result: TestResult) {
        titleLabel.text = result.categoryTitle
        dateLabel.text = "\(result.formattedDate) • +\(result.xpEarned) XP"
        scoreLabel.text = "\(Int(result.scorePercentage.rounded()))% (\(result.grade.rawValue))"
        scoreLabel.textColor = result.grade.color
    }
}

