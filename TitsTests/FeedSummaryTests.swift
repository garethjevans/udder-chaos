import Foundation
import Testing
@testable import Tits

struct FeedSummaryTests {
    @Test func groupsCompletedFeedsByDayAndSide() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(secondsFromGMT: 0))
        let day = try #require(calendar.date(from: DateComponents(year: 2026, month: 8, day: 20)))

        let feeds = [
            FeedSession(side: .left, startedAt: day, endedAt: day.addingTimeInterval(10 * 60)),
            FeedSession(side: .left, startedAt: day.addingTimeInterval(3600), endedAt: day.addingTimeInterval(3700)),
            FeedSession(side: .right, startedAt: day.addingTimeInterval(7200), endedAt: day.addingTimeInterval(7500)),
            FeedSession(side: .right, startedAt: day.addingTimeInterval(8000))
        ]

        let summaries = FeedSummary.daily(from: feeds, calendar: calendar)

        #expect(summaries.count == 1)
        #expect(summaries[0].leftDuration == 700)
        #expect(summaries[0].rightDuration == 300)
        #expect(summaries[0].leftCount == 2)
        #expect(summaries[0].rightCount == 1)
        #expect(summaries[0].totalDuration == 1_000)
    }
}
