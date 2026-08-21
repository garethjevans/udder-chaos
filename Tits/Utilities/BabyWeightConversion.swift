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
}
