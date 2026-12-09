import Foundation
import CryptoKit

enum AuthError: LocalizedError {
    case emptyFields
    case invalidUsername
    case passwordTooShort
    case userAlreadyExists
    case invalidCredentials

    var errorDescription: String? {
        switch self {
        case .emptyFields:
            return "Please enter both a username and password."
        case .invalidUsername:
            return "Username must be at least 3 characters with no spaces."
        case .passwordTooShort:
            return "Password must be at least 4 characters long."
        case .userAlreadyExists:
            return "An account with this username already exists. Try signing in instead."
        case .invalidCredentials:
            return "Incorrect username or password. Please check your details and try again."
        }
    }
}

final class AuthService {
    static let shared = AuthService()

    private let rememberedUsernameKey = "quizpulse_remembered_username"
    private(set) var currentUser: UserProfile?
    private var currentPasswordHash: String = ""

    private init() {}

    func restoreSessionIfRemembered() -> Bool {
        guard let savedUsername = UserDefaults.standard.string(forKey: rememberedUsernameKey),
              let record = SQLiteManager.shared.fetchUser(username: savedUsername) else {
            return false
        }
        currentUser = GamificationService.shared.syncDailyStreak(for: record.profile)
        currentPasswordHash = record.passwordHash
        if let updated = currentUser {
            SQLiteManager.shared.saveUser(updated, passwordHash: currentPasswordHash)
        }
        HistoryStorage.shared.reloadForCurrentUser()
        return true
    }

    func register(username rawUsername: String, displayName rawDisplayName: String, password: String, rememberMe: Bool) -> Result<UserProfile, AuthError> {
        let username = rawUsername.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let displayName = rawDisplayName.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !username.isEmpty, !password.isEmpty else {
            return .failure(.emptyFields)
        }
        guard username.count >= 3, !username.contains(" ") else {
            return .failure(.invalidUsername)
        }
        guard password.count >= 4 else {
            return .failure(.passwordTooShort)
        }
        guard !SQLiteManager.shared.userExists(username: username) else {
            return .failure(.userAlreadyExists)
        }

        let profile = UserProfile(
            username: username,
            displayName: displayName.isEmpty ? username.capitalized : displayName,
            xp: 0,
            streakDays: 1,
            streakFreezes: 1,
            lastActiveDateString: Self.todayDateString(),
            unlockedBadgeIds: [],
            soundEnabled: true,
            watchedLessonCategories: [],
            checkedInStudySpots: [],
            isGuest: false
        )

        let hash = sha256(password)
        SQLiteManager.shared.saveUser(profile, passwordHash: hash)
        setActiveUser(profile, passwordHash: hash, rememberMe: rememberMe)
        return .success(profile)
    }

    func login(username rawUsername: String, password: String, rememberMe: Bool) -> Result<UserProfile, AuthError> {
        let username = rawUsername.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !username.isEmpty, !password.isEmpty else {
            return .failure(.emptyFields)
        }

        guard let record = SQLiteManager.shared.fetchUser(username: username),
              record.passwordHash == sha256(password) else {
            return .failure(.invalidCredentials)
        }

        let synced = GamificationService.shared.syncDailyStreak(for: record.profile)
        SQLiteManager.shared.saveUser(synced, passwordHash: record.passwordHash)
        setActiveUser(synced, passwordHash: record.passwordHash, rememberMe: rememberMe)
        return .success(synced)
    }

    func loginAsGuest(rememberMe: Bool) -> UserProfile {
        let guestKey = "guest_learner"
        if let existing = SQLiteManager.shared.fetchUser(username: guestKey) {
            let synced = GamificationService.shared.syncDailyStreak(for: existing.profile)
            SQLiteManager.shared.saveUser(synced, passwordHash: existing.passwordHash)
            setActiveUser(synced, passwordHash: existing.passwordHash, rememberMe: rememberMe)
            return synced
        }

        let guest = UserProfile(
            username: guestKey,
            displayName: "Guest Learner",
            xp: 0,
            streakDays: 1,
            streakFreezes: 1,
            lastActiveDateString: Self.todayDateString(),
            unlockedBadgeIds: [],
            soundEnabled: true,
            watchedLessonCategories: [],
            checkedInStudySpots: [],
            isGuest: true
        )
        SQLiteManager.shared.saveUser(guest, passwordHash: "guest")
        setActiveUser(guest, passwordHash: "guest", rememberMe: rememberMe)
        return guest
    }

    func updateCurrentUser(_ updated: UserProfile) {
        currentUser = updated
        SQLiteManager.shared.saveUser(updated, passwordHash: currentPasswordHash)
    }

    func logout() {
        currentUser = nil
        currentPasswordHash = ""
        UserDefaults.standard.removeObject(forKey: rememberedUsernameKey)
        HistoryStorage.shared.reloadForCurrentUser()
    }

    private func setActiveUser(_ profile: UserProfile, passwordHash: String, rememberMe: Bool) {
        currentUser = profile
        currentPasswordHash = passwordHash
        if rememberMe {
            UserDefaults.standard.set(profile.username, forKey: rememberedUsernameKey)
        } else {
            UserDefaults.standard.removeObject(forKey: rememberedUsernameKey)
        }
        HistoryStorage.shared.reloadForCurrentUser()
    }

    private func sha256(_ input: String) -> String {
        let digest = SHA256.hash(data: Data(input.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    static func todayDateString() -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}

