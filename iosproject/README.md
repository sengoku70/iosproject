# QuizPulse - iOS Test & Result App

A native iOS assessment application built with **SwiftUI** and modern iOS architecture. It allows users to take timed or untimed tests across multiple categories, view animated scoring results, inspect detailed question-by-question answer reviews with explanations, and track progress over time.

---

## 📱 Features

- **Test Taking Experience**:
  - Interactive multiple-choice questions with animated selection feedback.
  - Optional countdown timer with visual urgency alerts.
  - Flagging questions for later review.
  - Real-time animated progress bar.
  - Question Overview Grid drawer for jumping between questions.
  - Safe submission safeguards (alerts if questions remain unanswered).

- **In-Depth Results Screen**:
  - Animated circular progress score ring showing overall percentage.
  - Performance grade badges (`A+`, `A`, `B`, `C`, `F`) with personalized feedback.
  - Breakdown bar showing correct, incorrect, and skipped counts.
  - Summary cards for Accuracy, Time Taken, Passing Status, and Score.
  - Native **ShareLink** to share test results with others.

- **Comprehensive Answer Review**:
  - Filter answers by: **All**, **Incorrect Only**, or **Correct Only**.
  - Highlights user selection vs. the correct answer.
  - In-depth **Key Concept & Explanation** for each question.

- **History & Analytics**:
  - Persistent history stored via `UserDefaults` with JSON encoding.
  - Filter past test attempts by category.
  - Tap any past test to view its full results and answer review.
  - Swipe to delete individual results or clear all history.
  - Analytics dashboard showing average scores, personal bests, pass rates, and category mastery progress.

- **Question Categories (80+ Questions Total)**:
  1. 💬 **Tech Communication**: RFCs & ADRs, Blameless Post-Mortems, Constructive Code Reviews, Incident Commander roles, Stakeholder Alignment, Async vs Sync workflows, C4 Architecture Model, and Conway's Law.
  2. 📱 **iOS & Swift**: SwiftUI, Concurrency, Actors, `@MainActor`, `Sendable`, ARC, Optionals, and Memory Safety.
  3. 💻 **Data Structures & Algorithms**: Big-O, Binary Search Trees, Min-Heaps, Tries, Dijkstra's algorithm, Dynamic Programming, and Floyd's Cycle Detection.
  4. 🧠 **Tech & Computer Science**: TCP 3-Way Handshake, HTTP codes, Thread vs. Process, DNS, CPU caching, Git Rebase vs. Merge, Docker vs. VMs, and ACID.
  5. 🚀 **Cloud & Web Architecture**: REST principles, Microservices, CAP Theorem, JWTs, CDNs, WebSockets, Circuit Breakers, and Database Sharding.
  6. ⚡ **Mixed Challenge**: Blitz tests or 30-question comprehensive exams across all domains.

---

## 🛠️ Project Structure

```
iosproject/
├── TestResultApp.xcodeproj/
│   ├── project.pbxproj
│   └── xcshareddata/xcschemes/TestResultApp.xcscheme
└── TestResultApp/
    ├── App/
    │   └── TestResultApp.swift
    ├── Models/
    │   ├── Difficulty.swift
    │   ├── QuizCategory.swift
    │   ├── Question.swift
    │   └── TestResult.swift
    ├── Services/
    │   ├── QuestionBank.swift
    │   └── HistoryStorage.swift
    ├── ViewModels/
    │   └── QuizViewModel.swift
    ├── Views/
    │   ├── MainTabView.swift
    │   ├── Home/
    │   │   ├── HomeView.swift
    │   │   ├── CategoryCard.swift
    │   │   └── TestConfigSheet.swift
    │   ├── Quiz/
    │   │   ├── ActiveQuizView.swift
    │   │   ├── OptionButton.swift
    │   │   ├── QuestionGridSheet.swift
    │   │   └── QuizTimerView.swift
    │   ├── Result/
    │   │   ├── ResultView.swift
    │   │   ├── ScoreBreakdownBar.swift
    │   │   └── ReviewAnswersView.swift
    │   ├── History/
    │   │   ├── HistoryView.swift
    │   │   └── ResultRowCard.swift
    │   ├── Analytics/
    │   │   └── AnalyticsView.swift
    │   └── Components/
    │       ├── CircularScoreRing.swift
    │       └── StatCard.swift
    └── Assets.xcassets/
```

---

## 🚀 How to Run the App

1. Double-click `TestResultApp.xcodeproj` or run:
   ```bash
   open TestResultApp.xcodeproj
   ```
2. In Xcode, select an iPhone Simulator (e.g. iPhone 16 Pro) from the run destination menu at the top.
3. Press **Cmd + R** (or click the **Play** button) to build and run the app.
