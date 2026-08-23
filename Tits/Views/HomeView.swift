import SwiftData
import SwiftUI

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FeedSession.startedAt, order: .reverse) private var feeds: [FeedSession]
    @Query(sort: \MedicationEvent.takenAt, order: .reverse) private var medications: [MedicationEvent]
    @Query(sort: \BloodPressureReading.recordedAt, order: .reverse) private var bloodPressureReadings: [BloodPressureReading]
    @Query(sort: \NappyEvent.changedAt, order: .reverse) private var nappies: [NappyEvent]
    @Query(sort: \BabyWeightReading.recordedAt, order: .reverse) private var weights: [BabyWeightReading]

    @State private var selectedSide: FeedSide = .left
    @State private var showingMedicationSheet = false
    @State private var showingBloodPressureSheet = false
    @State private var showingManualFeedSheet = false
    @State private var showingNappySheet = false
    @State private var showingWeightSheet = false

    private var activeFeed: FeedSession? { feeds.first(where: \.isActive) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    feedCard
                    actionButtons
                    recentSummary
                }
                .padding()
            }
            .background(AppTheme.background)
            .navigationTitle("Udder Chaos")
            .sheet(isPresented: $showingMedicationSheet) {
                MedicationFormView()
            }
            .sheet(isPresented: $showingBloodPressureSheet) {
                BloodPressureFormView()
            }
            .sheet(isPresented: $showingManualFeedSheet) {
                ManualFeedFormView()
            }
            .sheet(isPresented: $showingNappySheet) {
                NappyFormView()
            }
            .sheet(isPresented: $showingWeightSheet) {
                BabyWeightFormView()
            }
        }
    }

    private var feedCard: some View {
        VStack(spacing: 16) {
            if let activeFeed {
                Text(activeFeed.isPaused ? "Feed paused" : "Feeding on the \(activeFeed.side.title.lowercased())")
                    .font(.headline)
                SwiftUI.TimelineView(.periodic(from: .now, by: 1)) { context in
                    Text(DurationFormatter.timerString(from: activeFeed.duration(at: context.date)))
                        .font(.system(size: 42, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                }

                HStack(spacing: 12) {
                    Button {
                        activeFeed.isPaused ? activeFeed.resume() : activeFeed.pause()
                    } label: {
                        Label(
                            activeFeed.isPaused ? "Resume" : "Pause",
                            systemImage: activeFeed.isPaused ? "play.fill" : "pause.fill"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.accent)

                    Button("Stop", role: .destructive) {
                        activeFeed.stop()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.bloodPressure)
                    .frame(maxWidth: .infinity)
                }
                .controlSize(.large)
            } else {
                Picker("Side", selection: $selectedSide) {
                    ForEach(FeedSide.allCases) { side in
                        Text(side.title).tag(side)
                    }
                }
                .pickerStyle(.segmented)

                Button {
                    modelContext.insert(FeedSession(side: selectedSide))
                } label: {
                    Label("Start Feed", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(selectedSide == .left ? AppTheme.leftFeed : AppTheme.rightFeed)
                .controlSize(.large)
            }
        }
        .chaosCard()
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                showingManualFeedSheet = true
            } label: {
                Label("Add Feed Manually", systemImage: "plus.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .tint(AppTheme.accent)

            Button {
                showingNappySheet = true
            } label: {
                Label("Log Nappy", systemImage: "figure.child")
                    .frame(maxWidth: .infinity)
            }
            .tint(AppTheme.nappy)

            Button {
                showingMedicationSheet = true
            } label: {
                Label("Log Medication", systemImage: "pills.fill")
                    .frame(maxWidth: .infinity)
            }
            .tint(AppTheme.medication)

            Button {
                showingBloodPressureSheet = true
            } label: {
                Label("Record Blood Pressure", systemImage: "heart.text.square.fill")
                    .frame(maxWidth: .infinity)
            }
            .tint(AppTheme.bloodPressure)

            Button {
                showingWeightSheet = true
            } label: {
                Label("Record Baby Weight", systemImage: "scalemass.fill")
                    .frame(maxWidth: .infinity)
            }
            .tint(AppTheme.weight)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
    }

    private var recentSummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent")
                .font(.title2.bold())

            if let feed = feeds.first(where: { !$0.isActive }) {
                Label {
                    Text("Last feed: \(feed.side.title), \(DurationFormatter.string(from: feed.duration))")
                } icon: {
                    Image(systemName: "drop.fill")
                        .foregroundStyle(feed.side == .left ? AppTheme.leftFeed : AppTheme.rightFeed)
                }
            } else {
                Text("No completed feeds yet")
                    .foregroundStyle(.secondary)
            }

            if let medication = medications.first {
                Label("Latest medication: \(medication.name) \(medication.dose)", systemImage: "pills")
                    .foregroundStyle(AppTheme.medication)
            } else {
                Text("No medication logged yet")
                    .foregroundStyle(.secondary)
            }

            if let reading = bloodPressureReadings.first {
                Label("Latest blood pressure: \(reading.displayValue)", systemImage: "heart.text.square")
                    .foregroundStyle(AppTheme.bloodPressure)
            } else {
                Text("No blood pressure recorded yet")
                    .foregroundStyle(.secondary)
            }

            if let nappy = nappies.first {
                Label("Latest nappy: \(nappy.type.title)", systemImage: nappy.type.systemImage)
                    .foregroundStyle(AppTheme.nappy)
            } else {
                Text("No nappies logged yet")
                    .foregroundStyle(.secondary)
            }

            if let weight = weights.first {
                Label("Latest weight: \(weight.displayValue)", systemImage: "scalemass")
                    .foregroundStyle(AppTheme.weight)
            } else {
                Text("No baby weight recorded yet")
                    .foregroundStyle(.secondary)
            }
        }
        .chaosCard()
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
