import UIKit

final class LeaderboardCell: UITableViewCell {
    static let reuseIdentifier = "LeaderboardCell"

    private let rankLabel = UILabel()
    private let nameLabel = UILabel()
    private let metaLabel = UILabel()
    private let xpLabel = UILabel()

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

        rankLabel.font = .systemFont(ofSize: 17, weight: .bold)
        rankLabel.textAlignment = .center
        rankLabel.widthAnchor.constraint(equalToConstant: 36).isActive = true

        nameLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        metaLabel.font = .preferredFont(forTextStyle: .caption1)
        metaLabel.textColor = .secondaryLabel

        let middleStack = UIStackView(arrangedSubviews: [nameLabel, metaLabel])
        middleStack.axis = .vertical
        middleStack.spacing = 2

        xpLabel.font = .systemFont(ofSize: 15, weight: .bold)
        xpLabel.textColor = .systemIndigo
        xpLabel.setContentHuggingPriority(.required, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [rankLabel, middleStack, xpLabel])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 12
        row.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            row.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    func configure(with entry: LeaderboardEntry) {
        rankLabel.text = "#\(entry.rank)"
        nameLabel.text = entry.displayName
        metaLabel.text = "Level \(entry.level)  •  \(entry.streakDays)d Streak"
        xpLabel.text = "\(entry.xp) XP"

        if entry.isCurrentUser {
            contentView.backgroundColor = .systemIndigo.withAlphaComponent(0.08)
            rankLabel.textColor = .systemIndigo
        } else {
            contentView.backgroundColor = .clear
            rankLabel.textColor = entry.rank <= 3 ? .systemOrange : .secondaryLabel
        }
    }
}

