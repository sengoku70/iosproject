import Foundation

enum AuthMode: Int {
    case login = 0
    case register = 1
}

final class AuthViewModel {
    var mode: AuthMode = .login

    func submit(username: String, displayName: String, password: String, rememberMe: Bool) -> Result<UserProfile, AuthError> {
        switch mode {
        case .login:
            return AuthService.shared.login(username: username, password: password, rememberMe: rememberMe)
        case .register:
            return AuthService.shared.register(
                username: username,
                displayName: displayName,
                password: password,
                rememberMe: rememberMe
            )
        }
    }

    func continueAsGuest(rememberMe: Bool) -> UserProfile {
        AuthService.shared.loginAsGuest(rememberMe: rememberMe)
    }
}

