import Testing
@testable import Tits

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
}
