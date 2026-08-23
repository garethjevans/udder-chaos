import Testing
@testable import UdderChaos

struct DurationFormatterTests {
    @Test func formatsMinutes() {
        #expect(DurationFormatter.string(from: 18 * 60) == "18m")
    }

    @Test func formatsHoursAndMinutes() {
        #expect(DurationFormatter.string(from: 75 * 60) == "1h 15m")
    }

    @Test func clampsNegativeDurations() {
        #expect(DurationFormatter.string(from: -10) == "0m")
    }
}
