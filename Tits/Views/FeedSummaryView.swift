import SwiftData
import SwiftUI

struct FeedSummaryView: View {
    @Query(sort: \FeedSession.startedAt, order: .reverse) private var feeds: [FeedSession]

    private var summaries: [DailyFeedSummary] {
        FeedSummary.daily(from: feeds)
    }

    var body: some View {
        NavigationStack {
            List {
                if summaries.isEmpty {
                    ContentUnavailableView(
                        "No completed feeds",
                        systemImage: "chart.bar",
                        description: Text("Daily left and right totals will appear here.")
                    )
                } else {
                    ForEach(summaries) { summary in
                        Section {
                            sideRow(
                                title: "Left",
                                duration: summary.leftDuration,
                                count: summary.leftCount,
                                color: AppTheme.leftFeed
                            )
                            sideRow(
                                title: "Right",
                                duration: summary.rightDuration,
                                count: summary.rightCount,
                                color: AppTheme.rightFeed
                            )
                            HStack {
                                Text("Total").bold()
                                Spacer()
                                Text(DurationFormatter.string(from: summary.totalDuration))
                                    .bold()
                                Text("· \(summary.totalCount) feeds")
                                    .foregroundStyle(.secondary)
                            }
                        } header: {
                            Text(summary.date, format: .dateTime.weekday(.wide).day().month(.wide))
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle("Feeding Summary")
        }
    }

    private func sideRow(
        title: String,
        duration: TimeInterval,
        count: Int,
        color: Color
    ) -> some View {
        HStack {
            Label(title, systemImage: "drop.fill")
                .foregroundStyle(color)
            Spacer()
            Text(DurationFormatter.string(from: duration))
            Text("· \(count) feeds")
                .foregroundStyle(.secondary)
        }
    }
}
