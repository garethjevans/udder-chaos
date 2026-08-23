import Foundation

enum BabyWeightConversion {
    static let gramsPerPound = 453.59237
    static let gramsPerOunce = 28.349523125

    static func grams(kilograms: Double) -> Double {
        kilograms * 1_000
    }

    static func grams(pounds: Double, ounces: Double) -> Double {
        pounds * gramsPerPound + ounces * gramsPerOunce
    }

    static func poundsAndOunces(fromGrams grams: Double) -> (pounds: Int, ounces: Double) {
        let totalOunces = grams / gramsPerOunce
        let pounds = Int(totalOunces / 16)
        return (pounds, totalOunces - Double(pounds * 16))
    }

    static func kilogramsString(fromGrams grams: Double) -> String {
        String(format: "%.2f kg", grams / 1_000)
    }

    static func poundsAndOuncesString(fromGrams grams: Double) -> String {
        poundsAndOuncesString(fromPounds: grams / gramsPerPound)
    }

    static func poundsAndOuncesString(fromPounds pounds: Double) -> String {
        let totalOunces = max(0, Int((pounds * 16).rounded()))
        return "\(totalOunces / 16) lb \(totalOunces % 16) oz"
    }
}
