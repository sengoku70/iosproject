import UIKit

final class CircularProgressView: UIView {
    private let trackLayer = CAShapeLayer()
    private let progressLayer = CAShapeLayer()
    private let percentageLabel = UILabel()
    private let gradeLabel = UILabel()

    var lineWidth: CGFloat = 14 {
        didSet { setNeedsLayout() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayers()
    }

    private func setupLayers() {
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = UIColor.systemGray5.cgColor
        trackLayer.lineCap = .round
        layer.addSublayer(trackLayer)

        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = UIColor.systemGreen.cgColor
        progressLayer.lineCap = .round
        progressLayer.strokeEnd = 0
        layer.addSublayer(progressLayer)

        percentageLabel.font = .systemFont(ofSize: 28, weight: .bold)
        percentageLabel.textAlignment = .center
        percentageLabel.textColor = .label

        gradeLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        gradeLabel.textAlignment = .center
        gradeLabel.textColor = .secondaryLabel

        let stack = UIStackView(arrangedSubviews: [percentageLabel, gradeLabel])
        stack.axis = .vertical
        stack.spacing = 2
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = max(10, (min(bounds.width, bounds.height) - lineWidth) / 2)
        let path = UIBezierPath(
            arcCenter: center,
            radius: radius,
            startAngle: -.pi / 2,
            endAngle: 1.5 * .pi,
            clockwise: true
        )
        trackLayer.lineWidth = lineWidth
        trackLayer.path = path.cgPath

        progressLayer.lineWidth = lineWidth
        progressLayer.path = path.cgPath
    }

    func configure(percentage: Double, grade: Grade) {
        let clamped = min(max(percentage / 100.0, 0.0), 1.0)
        percentageLabel.text = "\(Int(percentage.rounded()))%"
        gradeLabel.text = "Grade \(grade.rawValue)"
        progressLayer.strokeColor = grade.color.cgColor

        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.fromValue = 0
        animation.toValue = clamped
        animation.duration = 0.8
        animation.timingFunction = CAMediaTimingFunction(name: .easeOut)
        progressLayer.strokeEnd = CGFloat(clamped)
        progressLayer.add(animation, forKey: "progressAnim")
    }
}

