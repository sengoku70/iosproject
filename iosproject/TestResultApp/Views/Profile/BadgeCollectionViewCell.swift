import UIKit

final class BadgeCollectionViewCell: UICollectionViewCell {
    static let reuseIdentifier = "BadgeCollectionViewCell"

    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let statusLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCell()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }

    private func setupCell() {
        contentView.backgroundColor = .secondarySystemGroupedBackground
        contentView.layer.cornerRadius = 14
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = UIColor.systemGray5.cgColor

        iconView.contentMode = .scaleAspectFit
        iconView.heightAnchor.constraint(equalToConstant: 32).isActive = true

        titleLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 2

        statusLabel.font = .systemFont(ofSize: 10, weight: .medium)
        statusLabel.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [iconView, titleLabel, statusLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 6),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
    }

    func configure(badge: BadgeID, unlocked: Bool) {
        iconView.image = UIImage(systemName: badge.iconName)
        titleLabel.text = badge.title

        if unlocked {
            iconView.tintColor = badge.accentColor
            titleLabel.textColor = .label
            statusLabel.text = "Unlocked"
            statusLabel.textColor = badge.accentColor
            contentView.alpha = 1.0
            contentView.layer.borderColor = badge.accentColor.withAlphaComponent(0.45).cgColor
        } else {
            iconView.tintColor = .systemGray3
            titleLabel.textColor = .secondaryLabel
            statusLabel.text = "Locked"
            statusLabel.textColor = .tertiaryLabel
            contentView.alpha = 0.65
            contentView.layer.borderColor = UIColor.systemGray5.cgColor
        }
        accessibilityLabel = "\(badge.title), \(unlocked ? "Unlocked" : "Locked")"
    }
}

