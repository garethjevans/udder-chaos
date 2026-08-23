import Testing
@testable import UdderChaos

struct BabyWeightConversionTests {
    @Test func convertsKilogramsToGrams() {
        #expect(BabyWeightConversion.grams(kilograms: 3.5) == 3_500)
    }

    @Test func convertsPoundsAndOuncesToGrams() {
        let grams = BabyWeightConversion.grams(pounds: 7, ounces: 8)
        #expect(abs(grams - 3_401.942775) < 0.001)
    }

    @Test func splitsGramsIntoPoundsAndOunces() {
        let result = BabyWeightConversion.poundsAndOunces(fromGrams: 3_401.942775)
        #expect(result.pounds == 7)
        #expect(abs(result.ounces - 8) < 0.001)
    }

    @Test func formatsWeightWithoutEngineeringOrDecimalPounds() {
        #expect(BabyWeightConversion.kilogramsString(fromGrams: 3_500) == "3.50 kg")
        #expect(BabyWeightConversion.poundsAndOuncesString(fromGrams: 3_401.942775) == "7 lb 8 oz")
        #expect(BabyWeightConversion.poundsAndOuncesString(fromPounds: 7.5) == "7 lb 8 oz")
    }
}
