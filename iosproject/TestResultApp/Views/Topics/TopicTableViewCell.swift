import UIKit

final class TopicTableViewCell: UITableViewCell {
    static let reuseIdentifier = "TopicTableViewCell"

    private let iconBadge = UIView()
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let statusLabel = UILabel()
    private let masteryProgress = UIProgressView(progressViewStyle: .default)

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

        iconBadge.layer.cornerRadius = 12
        iconBadge.translatesAutoresizingMaskIntoConstraints = false
        iconBadge.widthAnchor.constraint(equalToConstant: 46).isActive = true
        iconBadge.heightAnchor.constraint(equalToConstant: 46).isActive = true

        iconView.tintColor = .white
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconBadge.addSubview(iconView)
        NSLayoutConstraint.activate([
            iconView.centerXAnchor.constraint(equalTo: iconBadge.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconBadge.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 24),
            iconView.heightAnchor.constraint(equalToConstant: 24)
        ])

        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.adjustsFontForContentSizeCategory = true

        subtitleLabel.font = .preferredFont(forTextStyle: .caption1)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 2
        subtitleLabel.adjustsFontForContentSizeCategory = true

        statusLabel.font = .systemFont(ofSize: 12, weight: .medium)
        statusLabel.textColor = .systemIndigo

        masteryProgress.trackTintColor = .systemGray5
        masteryProgress.layer.cornerRadius = 2
        masteryProgress.clipsToBounds = true

        let textStack = UIStackView(arrangedSubviews: [
            titleLabel, subtitleLabel, statusLabel, masteryProgress
        ])
        textStack.axis = .vertical
        textStack.spacing = 4

        let mainStack = UIStackView(arrangedSubviews: [iconBadge, textStack])
        mainStack.axis = .horizontal
        mainStack.alignment = .center
        mainStack.spacing = 12
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(mainStack)
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            mainStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 14),
            mainStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            mainStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    func configure(with category: QuizCategory, statusText: String, mastery: Float) {
        iconBadge.backgroundColor = category.primaryColor
        iconView.image = UIImage(systemName: category.iconName)
        titleLabel.text = category.title
        subtitleLabel.text = category.subtitle
        statusLabel.text = statusText
        masteryProgress.progressTintColor = category.primaryColor
        masteryProgress.setProgress(mastery, animated: false)
        accessibilityLabel = "\(category.title), \(statusText)"
    }
}

