import Foundation
import Testing
@testable import UdderChaos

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

    @Test func pausedTimeIsExcludedFromFeedDuration() {
        let start = Date(timeIntervalSince1970: 1_000)
        let feed = FeedSession(side: .left, startedAt: start)

        feed.pause(at: start.addingTimeInterval(300))
        #expect(feed.duration(at: start.addingTimeInterval(600)) == 300)

        feed.resume(at: start.addingTimeInterval(600))
        #expect(feed.duration(at: start.addingTimeInterval(900)) == 600)

        feed.stop(at: start.addingTimeInterval(1_200))
        #expect(feed.duration == 900)
    }

    @Test func stoppingWhilePausedDoesNotCountThePausedInterval() {
        let start = Date(timeIntervalSince1970: 1_000)
        let feed = FeedSession(side: .right, startedAt: start)
        feed.pause(at: start.addingTimeInterval(120))
        feed.stop(at: start.addingTimeInterval(420))

        #expect(feed.duration == 120)
        #expect(!feed.isActive)
        #expect(!feed.isPaused)
    }
}
