import Foundation

enum WeightUnit: String, CaseIterable, Identifiable {
    case kilograms
    case poundsAndOunces

    var id: Self { self }
    var title: String { self == .kilograms ? "kg" : "lb / oz" }
}
