# QuizPulse (GamifyLearn CA-3) — UIKit & MVVM iOS App

A native **UIKit + Storyboards + MVVM** gamified learning application built in **Swift** for **INT372: iPhone Application Programming**.

---

## Implemented Screens (10 Total)

1. **Login / Create Account (`LoginViewController`)** — Sign In, Create Account, Guest Learner mode, `UISwitch` "Keep me signed in", `UITextField` keyboard handling, `UIAlertController` input validation, SHA-256 local password hashing (`CryptoKit`).
2. **Dashboard (`HomeViewController`)** — Learner XP, Level progress (`UIProgressView`), daily streak & freeze shields, smart Weak Topic recommendation, custom practice (`UISlider` + `UISegmentedControl` + 3-Heart Blitz `UISwitch`), and Reward Rules modal.
3. **Topics Catalog (`TopicsViewController`)** — Grouped `UITableView` with section headers/footers and custom `TopicTableViewCell`s showing category mastery.
4. **Micro-Lesson (`LessonViewController`)** — Topic notes (`UITextView`), offline spoken Audio Briefing (`AVSpeechSynthesizer`), Video Explainer (`AVPlayerViewController` / `AVPlayer`), and reference link (+15 study XP).
5. **Reference Docs (`WebDocsViewController`)** — In-app `WKWebView` with `UIProgressView`, `UIToolbar` navigation (Back, Forward, Refresh), and offline error banner.
6. **Interactive Quiz (`QuizViewController`)** — Live timer, progress bar, combo streak multiplier (`x1.5` / `x2.0`), 3-Heart Blitz mode, hint alerts, input validation before advancing, and instant concept explanations.
7. **Quiz Results & Review (`ResultViewController`)** — Animated circular score ring (`CAShapeLayer`), XP & badge unlock summary, segmented answer filter (`All / Incorrect / Correct`) in `UITableView`, and `UIActivityViewController` share sheet.
8. **Live Hub (`LiveChallengeViewController`)** — `URLSession` JSON Web Service integration + Community Leaderboard (`UITableView`) with sample benchmark peers and live user XP.
9. **Profile, Badges & History (`ProfileViewController`)** — 8 achievement badges in a `UICollectionView`, sound toggle (`UISwitch`), SQLite-backed quiz history with swipe-to-delete, and Logout (`UIAlertController` action sheet).
10. **Campus Study Spots (`StudyMapViewController`)** — `MapKit` (`MKMapView`) pins with study check-in XP rewards and badge unlock.

---

## Web Service Details

- **Provider:** Open Trivia Database (public JSON API, no API key required)
- **Endpoint:** `https://opentdb.com/api.php?amount=5&category=18&type=multiple`
- **Handling:** Shows `UIActivityIndicatorView` while loading, parses JSON via `Codable`, decodes HTML entities, and provides an error message + **Retry** + **Offline Practice Set** fallback when offline or malformed.

---

## Local Persistence

- **SQLite3 (`SQLiteManager.swift`)**: Stores `users` (XP, streaks, freeze shields, unlocked badges, sound preference) and `quiz_results` scoped per user.
- **UserDefaults (`AuthService.swift`)**: Stores only the active remembered username key for auto-login.

---

## Setup & Running in Xcode

1. Open `TestResultApp.xcodeproj` in **Xcode 15 or Xcode 16+** (Deployment Target: **iOS 16.0+**).
2. Select an iPhone Simulator (e.g., iPhone 16 or iPhone SE to verify responsive Auto Layout).
3. Press **Cmd + R** to build and run.

## Known Limitations

- Sample leaderboard peers and campus study spot pins use local benchmark data because no dedicated multi-user backend server is deployed.
- Build/simulator runtime should be verified in Xcode on macOS (this workspace was authored on Windows without `xcodebuild`).
