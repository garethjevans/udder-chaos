import Foundation

struct DailyFeedSummary: Identifiable, Equatable {
    let date: Date
    let leftDuration: TimeInterval
    let rightDuration: TimeInterval
    let leftCount: Int
    let rightCount: Int

    var id: Date { date }
    var totalDuration: TimeInterval { leftDuration + rightDuration }
    var totalCount: Int { leftCount + rightCount }
}

enum FeedSummary {
    static func daily(
        from feeds: [FeedSession],
        calendar: Calendar = .current
    ) -> [DailyFeedSummary] {
        let completed = feeds.filter { $0.endedAt != nil }
        let grouped = Dictionary(grouping: completed) {
            calendar.startOfDay(for: $0.startedAt)
        }

        return grouped.map { date, feeds in
            let left = feeds.filter { $0.side == .left }
            let right = feeds.filter { $0.side == .right }
            return DailyFeedSummary(
                date: date,
                leftDuration: left.reduce(0) { $0 + $1.duration },
                rightDuration: right.reduce(0) { $0 + $1.duration },
                leftCount: left.count,
                rightCount: right.count
            )
        }
        .sorted { $0.date > $1.date }
    }
}
