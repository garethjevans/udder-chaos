import Foundation
import SwiftData

@Model
final class BloodPressureReading {
    var id: UUID
    var systolic: Int
    var diastolic: Int
    var pulse: Int?
    var recordedAt: Date
    var notes: String

    init(
        id: UUID = UUID(),
        systolic: Int,
        diastolic: Int,
        pulse: Int? = nil,
        recordedAt: Date = .now,
        notes: String = ""
    ) {
        self.id = id
        self.systolic = systolic
        self.diastolic = diastolic
        self.pulse = pulse
        self.recordedAt = recordedAt
        self.notes = notes
    }

    var displayValue: String { "\(systolic)/\(diastolic) mmHg" }
}
