import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    static var current: SceneDelegate? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.delegate as? SceneDelegate
    }

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        let storyboard = UIStoryboard(name: "Main", bundle: nil)

        let initialVC: UIViewController
        if AuthService.shared.restoreSessionIfRemembered() {
            initialVC = storyboard.instantiateViewController(withIdentifier: "MainTabBarController")
        } else {
            initialVC = storyboard.instantiateViewController(withIdentifier: "LoginViewController")
        }

        window.rootViewController = initialVC
        window.makeKeyAndVisible()
        self.window = window
    }

    func switchToMainTabs() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let tabBar = storyboard.instantiateViewController(withIdentifier: "MainTabBarController")
        setRootViewController(tabBar)
    }

    func switchToLogin() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let loginVC = storyboard.instantiateViewController(withIdentifier: "LoginViewController")
        setRootViewController(loginVC)
    }

    private func setRootViewController(_ viewController: UIViewController) {
        guard let window = window else { return }
        UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve) {
            window.rootViewController = viewController
        }
    }
}

