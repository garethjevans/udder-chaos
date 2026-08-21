import Foundation
import SwiftData

@Model
final class BabyWeightReading {
    var id: UUID
    var grams: Double
    var recordedAt: Date
    var notes: String
    var preferredUnitRawValue: String

    init(
        id: UUID = UUID(),
        grams: Double,
        recordedAt: Date = .now,
        notes: String = "",
        preferredUnit: WeightUnit = .kilograms
    ) {
        self.id = id
        self.grams = grams
        self.recordedAt = recordedAt
        self.notes = notes
        self.preferredUnitRawValue = preferredUnit.rawValue
    }

    var preferredUnit: WeightUnit {
        get { WeightUnit(rawValue: preferredUnitRawValue) ?? .kilograms }
        set { preferredUnitRawValue = newValue.rawValue }
    }

    var kilograms: Double { grams / 1_000 }
    var pounds: Double { grams / 453.59237 }

    var displayValue: String {
        switch preferredUnit {
        case .kilograms:
            return String(format: "%.3g kg", kilograms)
        case .poundsAndOunces:
            let totalOunces = Int((grams / 28.349523125).rounded())
            return "\(totalOunces / 16) lb \(totalOunces % 16) oz"
        }
    }
}
