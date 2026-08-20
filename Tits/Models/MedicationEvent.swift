import Foundation
import SwiftData

@Model
final class MedicationEvent {
    var id: UUID
    var name: String
    var dose: String
    var takenAt: Date
    var notes: String

    init(
        id: UUID = UUID(),
        name: String,
        dose: String,
        takenAt: Date = .now,
        notes: String = ""
    ) {
        self.id = id
        self.name = name
        self.dose = dose
        self.takenAt = takenAt
        self.notes = notes
    }
}
