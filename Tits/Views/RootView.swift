import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "house.fill") }

            FeedSummaryView()
                .tabItem { Label("Summary", systemImage: "chart.bar.fill") }

            BloodPressureTrendsView()
                .tabItem { Label("BP Trends", systemImage: "chart.xyaxis.line") }

            TimelineView()
                .tabItem { Label("Timeline", systemImage: "clock.fill") }
        }
        .tint(AppTheme.primary)
        .foregroundStyle(AppTheme.primaryText)
    }
}
