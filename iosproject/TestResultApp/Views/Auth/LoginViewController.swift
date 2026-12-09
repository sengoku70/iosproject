import UIKit

final class LoginViewController: UIViewController, UITextFieldDelegate {
    private let viewModel = AuthViewModel()

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let modeSegmentedControl = UISegmentedControl(items: ["Sign In", "Create Account"])
    private let displayNameField = UITextField()
    private let usernameField = UITextField()
    private let passwordField = UITextField()
    private let rememberSwitch = UISwitch()
    private let primaryButton = UIButton(type: .system)
    private let guestButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.subviews.forEach { $0.removeFromSuperview() }
        setupUI()
        registerKeyboardObservers()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupUI() {
        view.backgroundColor = .systemGroupedBackground

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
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
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 28),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 24),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -24),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28)
        ])

        // App Logo & Title
        let logoView = UIImageView(image: UIImage(systemName: "bolt.shield.fill"))
        logoView.tintColor = .systemIndigo
        logoView.contentMode = .scaleAspectFit
        logoView.heightAnchor.constraint(equalToConstant: 72).isActive = true
        logoView.accessibilityLabel = "QuizPulse App Logo"

        let titleLabel = UILabel()
        titleLabel.text = "QuizPulse"
        titleLabel.font = .systemFont(ofSize: 32, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.adjustsFontForContentSizeCategory = true

        let subtitleLabel = UILabel()
        subtitleLabel.text = "Gamified Swift, CS & Architecture Micro-Learning"
        subtitleLabel.font = .preferredFont(forTextStyle: .subheadline)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        subtitleLabel.adjustsFontForContentSizeCategory = true

        // Segmented Control
        modeSegmentedControl.selectedSegmentIndex = 0
        modeSegmentedControl.addTarget(self, action: #selector(modeChanged), for: .valueChanged)
        modeSegmentedControl.accessibilityLabel = "Authentication mode selector"

        // Card Container
        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 16
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.05
        card.layer.shadowRadius = 8
        card.layer.shadowOffset = CGSize(width: 0, height: 3)

        let formStack = UIStackView()
        formStack.axis = .vertical
        formStack.spacing = 12
        formStack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(formStack)

        NSLayoutConstraint.activate([
            formStack.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            formStack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            formStack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            formStack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18)
        ])

        configureTextField(displayNameField, placeholder: "Display Name (e.g., Alex)", icon: "person.text.rectangle")
        displayNameField.isHidden = true
        displayNameField.returnKeyType = .next

        configureTextField(usernameField, placeholder: "Username (min 3 chars, no spaces)", icon: "person.fill")
        usernameField.autocapitalizationType = .none
        usernameField.autocorrectionType = .no
        usernameField.returnKeyType = .next

        configureTextField(passwordField, placeholder: "Password (min 4 chars)", icon: "lock.fill")
        passwordField.isSecureTextEntry = true
        passwordField.returnKeyType = .done

        let rememberRow = UIStackView()
        rememberRow.axis = .horizontal
        rememberRow.alignment = .center
        rememberRow.distribution = .equalSpacing

        let rememberLabel = UILabel()
        rememberLabel.text = "Keep me signed in"
        rememberLabel.font = .preferredFont(forTextStyle: .subheadline)
        rememberSwitch.isOn = true
        rememberSwitch.onTintColor = .systemIndigo
        rememberSwitch.accessibilityLabel = "Keep me signed in"

        rememberRow.addArrangedSubview(rememberLabel)
        rememberRow.addArrangedSubview(rememberSwitch)

        primaryButton.setTitle("Sign In", for: .normal)
        primaryButton.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        primaryButton.backgroundColor = .systemIndigo
        primaryButton.setTitleColor(.white, for: .normal)
        primaryButton.layer.cornerRadius = 12
        primaryButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        primaryButton.addTarget(self, action: #selector(primaryActionTapped), for: .touchUpInside)

        guestButton.setTitle("Continue as Guest Learner", for: .normal)
        guestButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        guestButton.setTitleColor(.systemIndigo, for: .normal)
        guestButton.backgroundColor = .systemIndigo.withAlphaComponent(0.1)
        guestButton.layer.cornerRadius = 12
        guestButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
        guestButton.addTarget(self, action: #selector(guestTapped), for: .touchUpInside)

        formStack.addArrangedSubview(modeSegmentedControl)
        formStack.addArrangedSubview(displayNameField)
        formStack.addArrangedSubview(usernameField)
        formStack.addArrangedSubview(passwordField)
        formStack.addArrangedSubview(rememberRow)
        formStack.addArrangedSubview(primaryButton)
        formStack.addArrangedSubview(guestButton)

        let infoLabel = UILabel()
        infoLabel.text = "Progress, streaks, and badges are stored locally in SQLite per account."
        infoLabel.font = .preferredFont(forTextStyle: .footnote)
        infoLabel.textColor = .secondaryLabel
        infoLabel.textAlignment = .center
        infoLabel.numberOfLines = 0

        contentStack.addArrangedSubview(logoView)
        contentStack.addArrangedSubview(titleLabel)
        contentStack.addArrangedSubview(subtitleLabel)
        contentStack.setCustomSpacing(24, after: subtitleLabel)
        contentStack.addArrangedSubview(card)
        contentStack.addArrangedSubview(infoLabel)

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    private func configureTextField(_ field: UITextField, placeholder: String, icon: String) {
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.font = .preferredFont(forTextStyle: .body)
        field.heightAnchor.constraint(equalToConstant: 44).isActive = true
        field.delegate = self

        let iconContainer = UIView(frame: CGRect(x: 0, y: 0, width: 32, height: 24))
        let imageView = UIImageView(image: UIImage(systemName: icon))
        imageView.tintColor = .secondaryLabel
        imageView.contentMode = .scaleAspectFit
        imageView.frame = CGRect(x: 8, y: 2, width: 18, height: 20)
        iconContainer.addSubview(imageView)
        field.leftView = iconContainer
        field.leftViewMode = .always
    }

    // MARK: - Actions
    @objc private func modeChanged() {
        let mode = AuthMode(rawValue: modeSegmentedControl.selectedSegmentIndex) ?? .login
        viewModel.mode = mode
        let isRegister = (mode == .register)
        UIView.animate(withDuration: 0.2) {
            self.displayNameField.isHidden = !isRegister
            self.primaryButton.setTitle(isRegister ? "Create Account" : "Sign In", for: .normal)
        }
    }

    @objc private func primaryActionTapped() {
        dismissKeyboard()
        let result = viewModel.submit(
            username: usernameField.text ?? "",
            displayName: displayNameField.text ?? "",
            password: passwordField.text ?? "",
            rememberMe: rememberSwitch.isOn
        )

        switch result {
        case .success:
            SoundFeedbackService.shared.playSelectionTap()
            SceneDelegate.current?.switchToMainTabs()
        case .failure(let error):
            showAlert(title: "Check Your Details", message: error.localizedDescription)
        }
    }

    @objc private func guestTapped() {
        dismissKeyboard()
        SoundFeedbackService.shared.playSelectionTap()
        _ = viewModel.continueAsGuest(rememberMe: rememberSwitch.isOn)
        SceneDelegate.current?.switchToMainTabs()
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    // MARK: - UITextFieldDelegate & Keyboard
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == displayNameField {
            usernameField.becomeFirstResponder()
        } else if textField == usernameField {
            passwordField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
            primaryActionTapped()
        }
        return true
    }

    private func registerKeyboardObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        scrollView.contentInset.bottom = frame.height + 16
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        scrollView.contentInset.bottom = 0
    }
}

