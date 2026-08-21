import Foundation

enum BloodPressureRange: String, CaseIterable, Identifiable {
    case sevenDays = "7 days"
    case thirtyDays = "30 days"
    case all = "All"

    var id: Self { self }

    func startDate(relativeTo date: Date, calendar: Calendar = .current) -> Date? {
        switch self {
        case .sevenDays:
            calendar.date(byAdding: .day, value: -7, to: date)
        case .thirtyDays:
            calendar.date(byAdding: .day, value: -30, to: date)
        case .all:
            nil
        }
    }
}

enum BloodPressureTrend {
    static func readings(
        from readings: [BloodPressureReading],
        range: BloodPressureRange,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [BloodPressureReading] {
        let filtered: [BloodPressureReading]
        if let startDate = range.startDate(relativeTo: now, calendar: calendar) {
            filtered = readings.filter { $0.recordedAt >= startDate && $0.recordedAt <= now }
        } else {
            filtered = readings
        }

        return filtered.sorted { $0.recordedAt < $1.recordedAt }
    }
}
