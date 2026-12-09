import SwiftUI

struct MainTabView: View {
    @StateObject private var quizViewModel = QuizViewModel()
    @StateObject private var historyStorage = HistoryStorage.shared
    
    var body: some View {
        TabView {
            HomeView(viewModel: quizViewModel)
                .tabItem {
                    Label("Tests", systemImage: "list.bullet.clipboard.fill")
                }
            
            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
            
            AnalyticsView()
                .tabItem {
                    Label("Analytics", systemImage: "chart.bar.xaxis")
                }
        }
    }
}
