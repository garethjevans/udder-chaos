import Foundation
import Testing
@testable import UdderChaos

struct BloodPressureTrendTests {
    @Test func filtersAndSortsReadingsWithinSelectedRange() {
        let calendar = Calendar(identifier: .gregorian)
        let now = Date(timeIntervalSince1970: 2_000_000)
        let recent = BloodPressureReading(systolic: 120, diastolic: 80, recordedAt: now.addingTimeInterval(-86_400))
        let newest = BloodPressureReading(systolic: 118, diastolic: 78, recordedAt: now)
        let old = BloodPressureReading(systolic: 125, diastolic: 82, recordedAt: now.addingTimeInterval(-10 * 86_400))

        let result = BloodPressureTrend.readings(
            from: [newest, old, recent],
            range: .sevenDays,
            now: now,
            calendar: calendar
        )

        #expect(result.map(\.id) == [recent.id, newest.id])
    }

    @Test func allRangeIncludesEveryReadingInDateOrder() {
        let later = BloodPressureReading(systolic: 120, diastolic: 80, recordedAt: Date(timeIntervalSince1970: 200))
        let earlier = BloodPressureReading(systolic: 121, diastolic: 81, recordedAt: Date(timeIntervalSince1970: 100))

        let result = BloodPressureTrend.readings(from: [later, earlier], range: .all)

        #expect(result.map(\.id) == [earlier.id, later.id])
    }
}
