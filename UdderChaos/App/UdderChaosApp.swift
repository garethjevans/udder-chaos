import SwiftData
import SwiftUI

@main
struct UdderChaosApp: App {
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
