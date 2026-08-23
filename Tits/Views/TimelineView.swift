import SwiftData
import SwiftUI

struct TimelineView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FeedSession.startedAt, order: .reverse) private var feeds: [FeedSession]
    @Query(sort: \MedicationEvent.takenAt, order: .reverse) private var medications: [MedicationEvent]
    @Query(sort: \BloodPressureReading.recordedAt, order: .reverse) private var bloodPressureReadings: [BloodPressureReading]
    @Query(sort: \NappyEvent.changedAt, order: .reverse) private var nappies: [NappyEvent]
    @Query(sort: \BabyWeightReading.recordedAt, order: .reverse) private var weights: [BabyWeightReading]
    @State private var editingItem: TimelineItem?

    private var items: [TimelineItem] {
        (feeds.map(TimelineItem.feed)
            + medications.map(TimelineItem.medication)
            + bloodPressureReadings.map(TimelineItem.bloodPressure)
            + nappies.map(TimelineItem.nappy)
            + weights.map(TimelineItem.weight))
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            List {
                if items.isEmpty {
                    ContentUnavailableView(
                        "No activity yet",
                        systemImage: "clock",
                        description: Text("Feeds, nappies, medications, and blood pressure readings will appear here.")
                    )
                } else {
                    ForEach(items) { item in
                        timelineRow(item)
                            .contentShape(Rectangle())
                            .onTapGesture { editingItem = item }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button("Delete", role: .destructive) {
                                    delete(item)
                                }
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                Button("Edit") {
                                    editingItem = item
                                }
                                .tint(AppTheme.primary)
                            }
                    }
                    .onDelete(perform: delete)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .navigationTitle("Timeline")
            .toolbar {
                if !items.isEmpty {
                    EditButton()
                }
            }
            .sheet(item: $editingItem) { item in
                switch item {
                case .feed(let feed):
                    ManualFeedFormView(feed: feed)
                case .medication(let medication):
                    MedicationFormView(medication: medication)
                case .bloodPressure(let reading):
                    BloodPressureFormView(reading: reading)
                case .nappy(let event):
                    NappyFormView(event: event)
                case .weight(let reading):
                    BabyWeightFormView(reading: reading)
                }
            }
        }
    }

    @ViewBuilder
    private func timelineRow(_ item: TimelineItem) -> some View {
        switch item {
        case .feed(let feed):
            Label {
                VStack(alignment: .leading) {
                    Text("\(feed.side.title) feed")
                        .font(.headline)
                    Text(feed.isPaused ? "Paused · \(DurationFormatter.string(from: feed.duration))" :
                            feed.isActive ? "In progress · \(DurationFormatter.string(from: feed.duration))" :
                            DurationFormatter.string(from: feed.duration))
                    Text(feed.startedAt, format: .dateTime.day().month().hour().minute())
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "drop.fill")
                    .foregroundStyle(feed.side == .left ? AppTheme.leftFeed : AppTheme.rightFeed)
            }
        case .medication(let medication):
            Label {
                VStack(alignment: .leading) {
                    Text(medication.name)
                        .font(.headline)
                    Text(medication.dose)
                    Text(medication.takenAt, format: .dateTime.day().month().hour().minute())
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "pills.fill").foregroundStyle(AppTheme.medication)
            }
        case .bloodPressure(let reading):
            Label {
                VStack(alignment: .leading) {
                    Text("Blood pressure")
                        .font(.headline)
                    Text(reading.displayValue)
                    if let pulse = reading.pulse {
                        Text("Pulse: \(pulse) bpm")
                    }
                    Text(reading.recordedAt, format: .dateTime.day().month().hour().minute())
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "heart.text.square.fill").foregroundStyle(AppTheme.bloodPressure)
            }
        case .nappy(let event):
            Label {
                VStack(alignment: .leading) {
                    Text("\(event.type.title) nappy")
                        .font(.headline)
                    if !event.comments.isEmpty {
                        Text(event.comments)
                    }
                    Text(event.changedAt, format: .dateTime.day().month().hour().minute())
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: event.type.systemImage).foregroundStyle(AppTheme.nappy)
            }
        case .weight(let reading):
            Label {
                VStack(alignment: .leading) {
                    Text("Baby weight").font(.headline)
                    Text(reading.displayValue)
                    if !reading.notes.isEmpty { Text(reading.notes) }
                    Text(reading.recordedAt, format: .dateTime.day().month().hour().minute())
                        .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "scalemass.fill").foregroundStyle(AppTheme.weight)
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            delete(items[index])
        }
    }

    private func delete(_ item: TimelineItem) {
        switch item {
        case .feed(let feed): modelContext.delete(feed)
        case .medication(let medication): modelContext.delete(medication)
        case .bloodPressure(let reading): modelContext.delete(reading)
        case .nappy(let event): modelContext.delete(event)
        case .weight(let reading): modelContext.delete(reading)
        }
    }
}

private enum TimelineItem: Identifiable {
    case feed(FeedSession)
    case medication(MedicationEvent)
    case bloodPressure(BloodPressureReading)
    case nappy(NappyEvent)
    case weight(BabyWeightReading)

    var id: UUID {
        switch self {
        case .feed(let feed): feed.id
        case .medication(let medication): medication.id
        case .bloodPressure(let reading): reading.id
        case .nappy(let event): event.id
        case .weight(let reading): reading.id
        }
    }

    var date: Date {
        switch self {
        case .feed(let feed): feed.startedAt
        case .medication(let medication): medication.takenAt
        case .bloodPressure(let reading): reading.recordedAt
        case .nappy(let event): event.changedAt
        case .weight(let reading): reading.recordedAt
        }
    }
}
