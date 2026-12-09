import Foundation
import SQLite3

private let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

final class SQLiteManager {
    static let shared = SQLiteManager()

    private var db: OpaquePointer?
    private let queue = DispatchQueue(label: "com.quizpulse.sqlite", qos: .userInitiated)

    private init() {
        openDatabase()
        createTables()
    }

    deinit {
        if db != nil {
            sqlite3_close(db)
        }
    }

    private func openDatabase() {
        guard let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return
        }
        let dbURL = docsURL.appendingPathComponent("quizpulse.sqlite")
        if sqlite3_open(dbURL.path, &db) != SQLITE_OK {
            print("SQLite: unable to open database at \(dbURL.path)")
            db = nil
        }
    }

    private func createTables() {
        let createUsersSQL = """
        CREATE TABLE IF NOT EXISTS users (
            username TEXT PRIMARY KEY,
            display_name TEXT NOT NULL,
            password_hash TEXT NOT NULL,
            xp INTEGER NOT NULL DEFAULT 0,
            streak_days INTEGER NOT NULL DEFAULT 1,
            streak_freezes INTEGER NOT NULL DEFAULT 1,
            last_active_date TEXT NOT NULL,
            unlocked_badges TEXT NOT NULL DEFAULT '[]',
            sound_enabled INTEGER NOT NULL DEFAULT 1,
            watched_lessons TEXT NOT NULL DEFAULT '[]',
            checked_spots TEXT NOT NULL DEFAULT '[]',
            is_guest INTEGER NOT NULL DEFAULT 0
        );
        """

        let createResultsSQL = """
        CREATE TABLE IF NOT EXISTS quiz_results (
            id TEXT PRIMARY KEY,
            username TEXT NOT NULL,
            date_timestamp REAL NOT NULL,
            payload_json TEXT NOT NULL
        );
        """

        queue.sync {
            executeSQL(createUsersSQL)
            executeSQL(createResultsSQL)
        }
    }

    private func executeSQL(_ sql: String) {
        guard let db = db else { return }
        var errorMessage: UnsafeMutablePointer<CChar>?
        if sqlite3_exec(db, sql, nil, nil, &errorMessage) != SQLITE_OK {
            if let errorMessage = errorMessage {
                print("SQLite error: \(String(cString: errorMessage))")
                sqlite3_free(errorMessage)
            }
        }
    }

    // MARK: - User Persistence
    func userExists(username: String) -> Bool {
        queue.sync {
            guard let db = db else { return false }
            let query = "SELECT 1 FROM users WHERE username = ? LIMIT 1;"
            var statement: OpaquePointer?
            defer { sqlite3_finalize(statement) }

            guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else { return false }
            sqlite3_bind_text(statement, 1, username, -1, SQLITE_TRANSIENT)
            return sqlite3_step(statement) == SQLITE_ROW
        }
    }

    func fetchUser(username: String) -> (profile: UserProfile, passwordHash: String)? {
        queue.sync {
            guard let db = db else { return nil }
            let query = """
            SELECT username, display_name, password_hash, xp, streak_days, streak_freezes,
                   last_active_date, unlocked_badges, sound_enabled, watched_lessons,
                   checked_spots, is_guest
            FROM users WHERE username = ? LIMIT 1;
            """
            var statement: OpaquePointer?
            defer { sqlite3_finalize(statement) }

            guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else { return nil }
            sqlite3_bind_text(statement, 1, username, -1, SQLITE_TRANSIENT)

            guard sqlite3_step(statement) == SQLITE_ROW else { return nil }

            let uname = columnText(statement, index: 0)
            let displayName = columnText(statement, index: 1)
            let passwordHash = columnText(statement, index: 2)
            let xp = Int(sqlite3_column_int(statement, 3))
            let streakDays = Int(sqlite3_column_int(statement, 4))
            let streakFreezes = Int(sqlite3_column_int(statement, 5))
            let lastActive = columnText(statement, index: 6)
            let badges = decodeStringArray(columnText(statement, index: 7))
            let soundEnabled = sqlite3_column_int(statement, 8) == 1
            let watchedLessons = decodeStringArray(columnText(statement, index: 9))
            let checkedSpots = decodeStringArray(columnText(statement, index: 10))
            let isGuest = sqlite3_column_int(statement, 11) == 1

            let profile = UserProfile(
                username: uname,
                displayName: displayName,
                xp: xp,
                streakDays: streakDays,
                streakFreezes: streakFreezes,
                lastActiveDateString: lastActive,
                unlockedBadgeIds: badges,
                soundEnabled: soundEnabled,
                watchedLessonCategories: watchedLessons,
                checkedInStudySpots: checkedSpots,
                isGuest: isGuest
            )
            return (profile, passwordHash)
        }
    }

    @discardableResult
    func saveUser(_ profile: UserProfile, passwordHash: String) -> Bool {
        queue.sync {
            guard let db = db else { return false }
            let sql = """
            INSERT OR REPLACE INTO users (
                username, display_name, password_hash, xp, streak_days, streak_freezes,
                last_active_date, unlocked_badges, sound_enabled, watched_lessons,
                checked_spots, is_guest
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
            """
            var statement: OpaquePointer?
            defer { sqlite3_finalize(statement) }

            guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return false }

            sqlite3_bind_text(statement, 1, profile.username, -1, SQLITE_TRANSIENT)
            sqlite3_bind_text(statement, 2, profile.displayName, -1, SQLITE_TRANSIENT)
            sqlite3_bind_text(statement, 3, passwordHash, -1, SQLITE_TRANSIENT)
            sqlite3_bind_int(statement, 4, Int32(profile.xp))
            sqlite3_bind_int(statement, 5, Int32(profile.streakDays))
            sqlite3_bind_int(statement, 6, Int32(profile.streakFreezes))
            sqlite3_bind_text(statement, 7, profile.lastActiveDateString, -1, SQLITE_TRANSIENT)
            sqlite3_bind_text(statement, 8, encodeStringArray(profile.unlockedBadgeIds), -1, SQLITE_TRANSIENT)
            sqlite3_bind_int(statement, 9, profile.soundEnabled ? 1 : 0)
            sqlite3_bind_text(statement, 10, encodeStringArray(profile.watchedLessonCategories), -1, SQLITE_TRANSIENT)
            sqlite3_bind_text(statement, 11, encodeStringArray(profile.checkedInStudySpots), -1, SQLITE_TRANSIENT)
            sqlite3_bind_int(statement, 12, profile.isGuest ? 1 : 0)

            return sqlite3_step(statement) == SQLITE_DONE
        }
    }

    // MARK: - Quiz Results Persistence
    func saveResult(_ result: TestResult, for username: String) {
        queue.sync {
            guard let db = db,
                  let data = try? JSONEncoder().encode(result),
                  let json = String(data: data, encoding: .utf8) else { return }

            let sql = "INSERT OR REPLACE INTO quiz_results (id, username, date_timestamp, payload_json) VALUES (?, ?, ?, ?);"
            var statement: OpaquePointer?
            defer { sqlite3_finalize(statement) }

            guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return }
            sqlite3_bind_text(statement, 1, result.id.uuidString, -1, SQLITE_TRANSIENT)
            sqlite3_bind_text(statement, 2, username, -1, SQLITE_TRANSIENT)
            sqlite3_bind_double(statement, 3, result.date.timeIntervalSince1970)
            sqlite3_bind_text(statement, 4, json, -1, SQLITE_TRANSIENT)
            _ = sqlite3_step(statement)
        }
    }

    func fetchResults(for username: String) -> [TestResult] {
        queue.sync {
            guard let db = db else { return [] }
            let sql = "SELECT payload_json FROM quiz_results WHERE username = ? ORDER BY date_timestamp DESC;"
            var statement: OpaquePointer?
            defer { sqlite3_finalize(statement) }

            guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return [] }
            sqlite3_bind_text(statement, 1, username, -1, SQLITE_TRANSIENT)

            var items: [TestResult] = []
            while sqlite3_step(statement) == SQLITE_ROW {
                let json = columnText(statement, index: 0)
                if let data = json.data(using: .utf8),
                   let decoded = try? JSONDecoder().decode(TestResult.self, from: data) {
                    items.append(decoded)
                }
            }
            return items
        }
    }

    func deleteResult(id: UUID, for username: String) {
        queue.sync {
            guard let db = db else { return }
            let sql = "DELETE FROM quiz_results WHERE id = ? AND username = ?;"
            var statement: OpaquePointer?
            defer { sqlite3_finalize(statement) }

            guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return }
            sqlite3_bind_text(statement, 1, id.uuidString, -1, SQLITE_TRANSIENT)
            sqlite3_bind_text(statement, 2, username, -1, SQLITE_TRANSIENT)
            _ = sqlite3_step(statement)
        }
    }

    func clearResults(for username: String) {
        queue.sync {
            guard let db = db else { return }
            let sql = "DELETE FROM quiz_results WHERE username = ?;"
            var statement: OpaquePointer?
            defer { sqlite3_finalize(statement) }

            guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return }
            sqlite3_bind_text(statement, 1, username, -1, SQLITE_TRANSIENT)
            _ = sqlite3_step(statement)
        }
    }

    // MARK: - Helpers
    private func columnText(_ statement: OpaquePointer?, index: Int32) -> String {
        guard let cString = sqlite3_column_text(statement, index) else { return "" }
        return String(cString: cString)
    }

    private func encodeStringArray(_ array: [String]) -> String {
        guard let data = try? JSONEncoder().encode(array),
              let str = String(data: data, encoding: .utf8) else { return "[]" }
        return str
    }

    private func decodeStringArray(_ json: String) -> [String] {
        guard let data = json.data(using: .utf8),
              let array = try? JSONDecoder().decode([String].self, from: data) else { return [] }
        return array
    }
}

