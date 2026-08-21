import SwiftData
import SwiftUI

@main
struct TitsApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(
            for: [
                FeedSession.self,
                MedicationEvent.self,
                BloodPressureReading.self,
                NappyEvent.self,
                BabyWeightReading.self
            ]
        )
    }
}
